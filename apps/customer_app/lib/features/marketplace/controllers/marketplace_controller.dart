import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../models/marketplace_category.dart';
import '../models/marketplace_product.dart';
import '../repositories/marketplace_repository.dart';

/// ترتيب معتمد من العقد؛ القيم الإنجليزية تُرسل كما هي للخادم.
enum MarketplaceOrdering {
  popular('-sold_count', 'الأكثر مبيعاً'),
  trending('-sold_7d', 'ترند الأسبوع'),
  rating('-avg_rating', 'الأعلى تقييماً'),
  priceAsc('price', 'السعر: الأقل'),
  priceDesc('-price', 'السعر: الأعلى'),
  newest('-created_at', 'الأحدث');

  const MarketplaceOrdering(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

/// حالة شاشة اكتشاف المنتجات: أقسام، بحث، ترتيب، وصفحات لا نهائية.
class MarketplaceController extends GetxController {
  MarketplaceController(this._repository);

  final MarketplaceRepository _repository;

  static const pageSize = 12;

  final categories = <MarketplaceCategory>[].obs;
  final products = <MarketplaceProduct>[].obs;
  final isFirstLoad = true.obs;
  final isLoadingMore = false.obs;
  final hasMore = false.obs;
  final error = RxnString();
  final categoriesError = RxnString();
  final query = ''.obs;
  final selectedCategory = ''.obs;
  final ordering = MarketplaceOrdering.popular.obs;
  final inStockOnly = false.obs;
  final minPrice = ''.obs;
  final maxPrice = ''.obs;

  final scrollController = ScrollController();
  final searchController = TextEditingController();

  int _page = 1;
  int _requestId = 0;
  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    _loadCategories();
    load();
  }

  Future<void> _loadCategories() async {
    categoriesError.value = null;
    try {
      final list = await _repository.categories(ordering: 'name');
      categories.assignAll(list);
    } catch (exception) {
      categoriesError.value = describeApiError(exception);
    }
  }

  Future<void> load({bool refresh = false}) async {
    final requestId = ++_requestId;
    error.value = null;
    if (refresh || products.isEmpty) isFirstLoad.value = true;
    isLoadingMore.value = false;

    try {
      final page = await _repository.products(
        page: 1,
        pageSize: pageSize,
        query: query.value,
        categoryName: selectedCategory.value,
        ordering: ordering.value.apiValue,
        inStock: inStockOnly.value ? true : null,
        minPrice: _priceQuery(minPrice.value),
        maxPrice: _priceQuery(maxPrice.value),
      );
      if (requestId != _requestId) return;
      products.assignAll(page.results);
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
      final page = await _repository.products(
        page: nextPage,
        pageSize: pageSize,
        query: query.value,
        categoryName: selectedCategory.value,
        ordering: ordering.value.apiValue,
        inStock: inStockOnly.value ? true : null,
        minPrice: _priceQuery(minPrice.value),
        maxPrice: _priceQuery(maxPrice.value),
      );
      if (requestId != _requestId) return;
      products.addAll(page.results);
      _page = nextPage;
      hasMore.value = page.hasMore;
    } catch (_) {
      // فشل «المزيد» لا يمسّ القائمة الحالية.
    } finally {
      if (requestId == _requestId) isLoadingMore.value = false;
    }
  }

  Future<void> refreshAll() async {
    await Future.wait([_loadCategories(), load(refresh: true)]);
  }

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

  void selectCategory(String name) {
    if (selectedCategory.value == name) return;
    selectedCategory.value = name;
    load(refresh: true);
  }

  void selectOrdering(MarketplaceOrdering value) {
    if (ordering.value == value) return;
    ordering.value = value;
    load(refresh: true);
  }

  void toggleInStockOnly(bool value) {
    if (inStockOnly.value == value) return;
    inStockOnly.value = value;
    load(refresh: true);
  }

  void applyPriceFilter({required String min, required String max}) {
    minPrice.value = min.trim();
    maxPrice.value = max.trim();
    load(refresh: true);
  }

  void clearPriceFilter() {
    minPrice.value = '';
    maxPrice.value = '';
    load(refresh: true);
  }

  bool get hasPriceFilter =>
      minPrice.value.isNotEmpty || maxPrice.value.isNotEmpty;

  String? _priceQuery(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return trimmed;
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