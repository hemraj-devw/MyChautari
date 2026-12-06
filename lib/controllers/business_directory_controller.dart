import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../data/models/business_model.dart';
import '../data/repositories/business_repo.dart';
import '../data/source/errors/check_api_status.dart';

/// Loads one page of the directory. Defaults to [BusinessRepo.list]; tests
/// pass a fake.
typedef BusinessListFetcher = Future<http.Response> Function({
  required int page,
  String search,
  int? typeId,
});

/// MyChautari: Businesses tab, "Businesses" list (the admin-posted directory).
class BusinessDirectoryController extends GetxController {
  BusinessDirectoryController({BusinessListFetcher? fetcher})
      : _fetchList = fetcher ?? BusinessRepo.list;

  static BusinessDirectoryController get to =>
      Get.find<BusinessDirectoryController>();

  final BusinessListFetcher _fetchList;

  List<BusinessListItem> items = [];
  List<BusinessType> types = [];
  int? selectedTypeId;
  TextEditingController searchCtrl = TextEditingController();

  late ScrollController scrollController;
  int page = 1;
  bool hasNextPage = true;
  bool isLoadMore = false;
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// True when the first page failed (network error, non-200 or an error
  /// status). The tab then shows "Could not load businesses" with Retry.
  bool hasError = false;

  /// Bumped on every list request. A response whose number isn't the latest
  /// is from an older search/type/page and is dropped.
  int _requestSeq = 0;

  /// Reloads the first page with the current search and type.
  /// Named refreshList, not refresh: GetxController.update() calls refresh(),
  /// so overriding refresh() would loop.
  Future refreshList() async {
    page = 1;
    hasNextPage = true;
    hasError = false;
    items = [];
    await _fetch(page: 1);
  }

  Future loadMore() async {
    if (!_isLoading &&
        !isLoadMore &&
        hasNextPage &&
        scrollController.hasClients &&
        scrollController.position.extentAfter < 300) {
      isLoadMore = true;
      update();
      page += 1;
      await _fetch(page: page, isLoadMoreRunning: true);
      isLoadMore = false;
      update();
    }
  }

  void selectType(int? id) {
    if (selectedTypeId == id) return;
    selectedTypeId = id;
    refreshList();
  }

  Future getTypes() async {
    http.Response response = await BusinessRepo.types();
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['status'] == 'success' && data['data'] is List) {
        types = (data['data'] as List)
            .whereType<Map>()
            .map((e) => BusinessType.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        update();
      }
    }
  }

  Future _fetch({required int page, bool isLoadMoreRunning = false}) async {
    final seq = ++_requestSeq;
    if (!isLoadMoreRunning) _isLoading = true;
    update();

    List<BusinessListItem>? fetched;
    bool lastPage = true;
    try {
      final http.Response response = await _fetchList(
        page: page,
        search: searchCtrl.text.trim(),
        typeId: selectedTypeId,
      );
      if (seq != _requestSeq) return; // stale: a newer request owns the list
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map && data['status'] == 'success' && data['data'] is Map) {
          final paginator = data['data'] as Map;
          fetched = (paginator['data'] is List)
              ? (paginator['data'] as List)
                  .whereType<Map>()
                  .map((e) =>
                      BusinessListItem.fromJson(Map<String, dynamic>.from(e)))
                  .toList()
              : <BusinessListItem>[];
          final current = int.tryParse('${paginator['current_page']}') ?? page;
          final last = int.tryParse('${paginator['last_page']}') ?? page;
          lastPage = fetched.isEmpty || current >= last;
        } else if (data is Map && data['status'] != 'success') {
          ApiStatus.checkStatus('${data['status']}', data['data']);
        }
      }
    } catch (_) {
      if (seq != _requestSeq) return;
      fetched = null; // bad JSON or a thrown fetch: treat as a failed load
    }

    if (!isLoadMoreRunning) _isLoading = false;
    if (fetched != null) {
      items = [...items, ...fetched];
      if (lastPage) hasNextPage = false;
    } else {
      hasNextPage = false;
      if (isLoadMoreRunning) {
        this.page = page - 1; // the page wasn't loaded
      } else {
        hasError = true;
      }
    }
    update();
  }

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController()..addListener(loadMore);
    getTypes();
    refreshList();
  }

  @override
  void onClose() {
    scrollController.dispose();
    searchCtrl.dispose();
    super.onClose();
  }
}
