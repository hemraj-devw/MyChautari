import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../data/models/business_model.dart';
import '../data/models/claim_business_model.dart' as claim;
import '../data/repositories/business_repo.dart';
import '../data/repositories/claim_business_repo.dart';
import '../data/source/errors/check_api_status.dart';
import '../utils/services/localstorage/hive.dart';
import '../utils/services/localstorage/keys.dart';

/// Businesses tab.
/// Tab 0 "Businesses": the directory (BusinessDirectoryController).
/// Tab 1 "My claims & requests": this controller. The user's business
/// requests come first, then the claims they have sent.
class ClaimBusinessController extends GetxController {
  static ClaimBusinessController get to => Get.find<ClaimBusinessController>();

  TextEditingController textEditingController = TextEditingController();
  TextEditingController fromDateEditingCtrlr = TextEditingController();
  TextEditingController toDateEditingCtrlr = TextEditingController();

  late ScrollController scrollController;
  int page = 1;
  bool isLoadMore = false;
  bool hasNextPage = true;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  late PageController pageController;
  int selectedIndex = 0;

  String claimType = "my";

  bool get isLoggedIn => HiveHelp.read(Keys.token) != null;

  List<claim.Datum> claimBusinessList = [];

  // MyChautari: the user's "add my business" requests, shown above the claims.
  List<BusinessRequest> myRequests = [];
  int requestsPage = 0;
  bool requestsHasNext = true;

  /// Loads the next requests page while there are more, then the claims.
  Future loadMore() async {
    if (selectedIndex != 1 || !isLoggedIn) return;
    if (!_isLoading &&
        !isLoadMore &&
        (requestsHasNext || hasNextPage) &&
        scrollController.hasClients &&
        scrollController.position.extentAfter < 300) {
      isLoadMore = true;
      update();
      await _loadNextPage(isLoadMoreRunning: true);
      if (kDebugMode) {
        debugPrint("====================loaded from load more: " + page.toString());
      }
      isLoadMore = false;
      update();
    }
  }

  Future _loadNextPage({bool isLoadMoreRunning = false}) async {
    if (requestsHasNext) {
      await getMyRequests(
          page: requestsPage + 1, isLoadMoreRunning: isLoadMoreRunning);
      // Requests finished on this page: start the claims right away.
      if (!requestsHasNext && claimBusinessList.isEmpty && hasNextPage) {
        page = 1;
        await getClaimBusinessList(
            claimType: claimType,
            page: page,
            from_date: fromDateEditingCtrlr.text,
            to_date: toDateEditingCtrlr.text,
            isLoadMoreRunning: isLoadMoreRunning);
      }
    } else if (hasNextPage) {
      page += 1;
      await getClaimBusinessList(
          claimType: claimType,
          page: page,
          from_date: fromDateEditingCtrlr.text,
          to_date: toDateEditingCtrlr.text,
          isLoadMoreRunning: isLoadMoreRunning);
    }
  }

  bool isSearchTapped = false;
  resetDataAfterSearching({bool? isFromOnRefreshIndicator = false}) {
    claimBusinessList.clear();
    myRequests.clear();
    page = 0;
    requestsPage = 0;
    isSearchTapped = true;
    hasNextPage = true;
    requestsHasNext = true;
    update();
  }

  /// Switches tab. Tab 1 loads its first page here; tab 0 has its own controller.
  void openTab(int index) {
    selectedIndex = index;
    if (pageController.hasClients) {
      pageController.animateToPage(index,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    }
    if (index == 1) {
      resetDataAfterSearching();
      reloadCurrentTab();
    } else {
      update();
    }
  }

  Future reloadCurrentTab() async {
    if (selectedIndex != 1) return;
    if (isLoggedIn) {
      _isLoading = true;
      update();
      await _loadNextPage();
      _isLoading = false;
      update();
    } else {
      hasNextPage = false;
      requestsHasNext = false;
      update();
    }
  }

  Future getMyRequests(
      {required int page, bool? isLoadMoreRunning = false}) async {
    http.Response response = await BusinessRepo.myRequests(page: page);
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['status'] == 'success' && data['data'] is Map) {
        final paginator = data['data'] as Map;
        final fetched = (paginator['data'] is List)
            ? (paginator['data'] as List)
                .whereType<Map>()
                .map((e) =>
                    BusinessRequest.fromJson(Map<String, dynamic>.from(e)))
                .toList()
            : <BusinessRequest>[];
        myRequests = [...myRequests, ...fetched];
        requestsPage = page;
        final current = int.tryParse('${paginator['current_page']}') ?? page;
        final last = int.tryParse('${paginator['last_page']}') ?? page;
        if (fetched.isEmpty || current >= last) requestsHasNext = false;
      } else {
        requestsHasNext = false;
        if (data['status'] != 'success') {
          ApiStatus.checkStatus('${data['status']}', data['data']);
        }
      }
    } else {
      requestsHasNext = false;
    }
    update();
  }

  Future getClaimBusinessList(
      {required int page,
      required String from_date,
      required String to_date,
      required String claimType,
      bool? isLoadMoreRunning = false}) async {
    http.Response response = await ClaimBusinessRepo.getClaimBusinessList(
      page: page,
      from_date: from_date,
      to_date: to_date,
      claimType: claimType,
    );

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        final fetchedData = data['data']['data'];
        claimBusinessList = [
          ...claimBusinessList,
          ...?claim.ClaimBusinessModel.fromJson(data).data!.data
        ];
        if (fetchedData.isEmpty || data['data']['next_page_url'] == null) {
          hasNextPage = false;
        }
        update();
      } else {
        hasNextPage = false;
        ApiStatus.checkStatus(data['status'], data['data']);
      }
    } else {
      hasNextPage = false;
    }
    update();
  }

  /// Date filter (claims only). Requests are reloaded too, unfiltered.
  Future applyDateFilter() async {
    resetDataAfterSearching();
    await reloadCurrentTab();
    fromDateEditingCtrlr.clear();
    toDateEditingCtrlr.clear();
  }

  @override
  void onInit() {
    super.onInit();
    claimType = "my";
    selectedIndex = 0;
    page = 0;
    pageController = PageController(initialPage: 0);
    scrollController = ScrollController()..addListener(loadMore);
  }

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
    claimBusinessList.clear();
    myRequests.clear();
  }
}
