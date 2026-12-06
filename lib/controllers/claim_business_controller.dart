import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../data/models/claim_business_model.dart' as claim;
import '../data/models/frontend_listing_model.dart' as l;
import '../data/repositories/claim_business_repo.dart';
import '../data/source/errors/check_api_status.dart';
import '../utils/services/localstorage/hive.dart';
import '../utils/services/localstorage/keys.dart';

/// Claim Business tab.
/// Tab 0 "Businesses": businesses the site added for their owners to claim.
/// Tab 1 "My Claims": claims the signed-in user has sent.
class ClaimBusinessController extends GetxController {
  static ClaimBusinessController get to => Get.find<ClaimBusinessController>();

  TextEditingController textEditingController = TextEditingController();
  TextEditingController fromDateEditingCtrlr = TextEditingController();
  TextEditingController toDateEditingCtrlr = TextEditingController();
  TextEditingController businessSearchCtrl = TextEditingController();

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
  List<l.Datum> claimableList = [];

  Future loadMore() async {
    if (!_isLoading &&
        !isLoadMore &&
        hasNextPage &&
        scrollController.hasClients &&
        scrollController.position.extentAfter < 300) {
      isLoadMore = true;
      update();
      page += 1;
      if (selectedIndex == 0) {
        await getClaimableBusinesses(page: page, isLoadMoreRunning: true);
      } else {
        await getClaimBusinessList(
            claimType: this.claimType,
            page: page,
            from_date: fromDateEditingCtrlr.text,
            to_date: toDateEditingCtrlr.text,
            isLoadMoreRunning: true);
      }
      if (kDebugMode) {
        debugPrint("====================loaded from load more: " + page.toString());
      }
      isLoadMore = false;
      update();
    }
  }

  bool isSearchTapped = false;
  resetDataAfterSearching({bool? isFromOnRefreshIndicator = false}) {
    claimBusinessList.clear();
    claimableList.clear();
    page = 1;
    isSearchTapped = true;
    hasNextPage = true;
    update();
  }

  /// Switches tab and loads its first page.
  void openTab(int index) {
    selectedIndex = index;
    if (pageController.hasClients) {
      pageController.animateToPage(index,
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
    }
    resetDataAfterSearching();
    reloadCurrentTab();
  }

  Future reloadCurrentTab() async {
    if (selectedIndex == 0) {
      await getClaimableBusinesses(page: 1);
    } else if (isLoggedIn) {
      await getClaimBusinessList(
          page: 1, claimType: claimType, from_date: '', to_date: '');
    } else {
      hasNextPage = false;
      update();
    }
  }

  Future getClaimableBusinesses(
      {required int page, bool? isLoadMoreRunning = false}) async {
    if (isLoadMoreRunning == false) {
      _isLoading = true;
    }
    update();
    http.Response response = await ClaimBusinessRepo.getClaimableBusinesses(
      page: page,
      search: businessSearchCtrl.text.trim(),
    );
    if (isLoadMoreRunning == false) {
      _isLoading = false;
    }

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        final items = l.FrontendListingModel.fromJson(data).data?.data ?? [];
        claimableList = [...claimableList, ...items];
        if (items.isEmpty || data['data']['next_page_url'] == null) {
          hasNextPage = false;
        }
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
      }
    } else {
      hasNextPage = false;
    }
    update();
  }

  Future getClaimBusinessList(
      {required int page,
      required String from_date,
      required String to_date,
      required String claimType,
      bool? isLoadMoreRunning = false}) async {
    if (isLoadMoreRunning == false) {
      _isLoading = true;
    }
    update();
    http.Response response = await ClaimBusinessRepo.getClaimBusinessList(
      page: page,
      from_date: from_date,
      to_date: to_date,
      claimType: claimType,
    );
    if (isLoadMoreRunning == false) {
      _isLoading = false;
    }
    update();

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data['status'] == 'success') {
        final fetchedData = data['data']['data'];
        claimBusinessList = [
          ...claimBusinessList,
          ...?claim.ClaimBusinessModel.fromJson(data).data!.data
        ];
        if (fetchedData.isEmpty) {
          hasNextPage = false;
        }
        update();
      } else {
        ApiStatus.checkStatus(data['status'], data['data']);
      }
    } else {
      claimBusinessList = [];
    }
  }

  @override
  void onInit() {
    super.onInit();
    claimType = "my";
    selectedIndex = 0;
    pageController = PageController(initialPage: 0);
    getClaimableBusinesses(page: page);
    scrollController = ScrollController()..addListener(loadMore);
  }

  @override
  void dispose() {
    super.dispose();
    scrollController.dispose();
    businessSearchCtrl.dispose();
    claimBusinessList.clear();
    claimableList.clear();
  }
}
