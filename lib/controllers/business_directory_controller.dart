import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../data/models/business_model.dart';
import '../data/repositories/business_repo.dart';
import '../data/source/errors/check_api_status.dart';

/// MyChautari: Businesses tab, "Businesses" list (the admin-posted directory).
class BusinessDirectoryController extends GetxController {
  static BusinessDirectoryController get to =>
      Get.find<BusinessDirectoryController>();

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

  /// Reloads the first page with the current search and type.
  /// Named refreshList, not refresh: GetxController.update() calls refresh(),
  /// so overriding refresh() would loop.
  Future refreshList() async {
    page = 1;
    hasNextPage = true;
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
    if (!isLoadMoreRunning) _isLoading = true;
    update();
    http.Response response = await BusinessRepo.list(
      page: page,
      search: searchCtrl.text.trim(),
      typeId: selectedTypeId,
    );
    if (!isLoadMoreRunning) _isLoading = false;

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      if (data['status'] == 'success' && data['data'] is Map) {
        final paginator = data['data'] as Map;
        final fetched = (paginator['data'] is List)
            ? (paginator['data'] as List)
                .whereType<Map>()
                .map((e) =>
                    BusinessListItem.fromJson(Map<String, dynamic>.from(e)))
                .toList()
            : <BusinessListItem>[];
        items = [...items, ...fetched];
        final current = int.tryParse('${paginator['current_page']}') ?? page;
        final last = int.tryParse('${paginator['last_page']}') ?? page;
        if (fetched.isEmpty || current >= last) hasNextPage = false;
      } else {
        hasNextPage = false;
        if (data['status'] != 'success') {
          ApiStatus.checkStatus('${data['status']}', data['data']);
        }
      }
    } else {
      hasNextPage = false;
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
