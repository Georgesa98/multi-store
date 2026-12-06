import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../models/store_public.dart';
import '../repositories/store_repository.dart';

/// حالة قائمة المتاجر: بحث مؤجّل، صفحات لا نهائية، سحب للتحديث.
class StoresController extends GetxController {
  StoresController(this._repository);

  final StoreRepository _repository;

  static const pageSize = 12;

  final stores = <StorePublic>[].obs;
  final isFirstLoad = true.obs;
  final isLoadingMore = false.obs;
  final hasMore = false.obs;
  final error = RxnString();
  final query = ''.obs;

  final scrollController = ScrollController();
  final searchController = TextEditingController();

  int _page = 1;
  int _requestId = 0;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    load();
  }

  /// تحميل الصفحة الأولى. `refresh` يمسح القائمة الحالية بعد النجاح.
  Future<void> load({bool refresh = false}) async {
    final requestId = ++_requestId;
    error.value = null;
    if (refresh || stores.isEmpty) isFirstLoad.value = true;
    isLoadingMore.value = false;

    try {
      final page = await _repository.browse(
        page: 1,
        pageSize: pageSize,
        query: query.value,
      );
      if (requestId != _requestId) return;
      stores.assignAll(page.results);
      _page = 1;
      hasMore.value = page.hasMore;
    } catch (exception) {
      if (requestId != _requestId) return;
      error.value = describeApiError(exception);
    } finally {
      if (requestId == _requestId) isFirstLoad.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isFirstLoad.value || isLoadingMore.value || !hasMore.value) return;

    final requestId = _requestId;
    final nextPage = _page + 1;
    isLoadingMore.value = true;

    try {
      final page = await _repository.browse(
        page: nextPage,
        pageSize: pageSize,
        query: query.value,
      );
      if (requestId != _requestId) return;
      stores.addAll(page.results);
      _page = nextPage;
      hasMore.value = page.hasMore;
    } catch (_) {
      // فشل «المزيد» لا يمسّ ما هو معروض؛ السحب للأسفل يعيد المحاولة.
    } finally {
      if (requestId == _requestId) isLoadingMore.value = false;
    }
  }

  /// البحث يتوقف 400 مللي ثانية بعد آخر ضغطة مفتاح.
  void onQueryChanged(String value) {
    query.value = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      load(refresh: true);
    });
  }

  void clearQuery() {
    query.value = '';
    searchController.clear();
    _debounce?.cancel();
    load(refresh: true);
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    if (scrollController.position.extentAfter > 400) return;
    loadMore();
  }

  @override
  void onClose() {
    _debounce?.cancel();
    scrollController.dispose();
    searchController.dispose();
    super.onClose();
  }
}
