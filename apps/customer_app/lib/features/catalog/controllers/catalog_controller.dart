import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../../stores/repositories/store_repository.dart';
import '../models/product.dart';
import '../models/product_category.dart';
import '../repositories/catalog_repository.dart';

/// كتالوج متجر واحد: الأقسام كمرشّحات، والمنتجات بصفحات لا نهائية.
///
/// القسم المختار يُرشَّح على الخادم (`?category=`) لا في الذاكرة: المتجر قد
/// يملك مئات المنتجات، وتصفية صفحة محمّلة وحدها تعطي نتيجة ناقصة.
class CatalogController extends GetxController {
  CatalogController(
    this._repository,
    this._stores,
    this.storeSlug,
    this.storeId,
    this.storeName,
    this.currencyCode,
  );

  final CatalogRepository _repository;
  final StoreRepository _stores;
  final String storeSlug;
  String storeId;
  final String storeName;
  final String currencyCode;

  static const pageSize = 12;

  final categories = <ProductCategory>[].obs;
  final products = <ProductSummary>[].obs;
  final selectedCategory = ''.obs;
  final isFirstLoad = true.obs;
  final isLoadingMore = false.obs;
  final hasMore = false.obs;
  final error = RxnString();

  final scrollController = ScrollController();

  int _page = 1;
  int _requestId = 0;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _resolveStoreId();
    await loadCategories();
    await load();
  }

  /// معرّف المتجر UUID مطلوب لفتح السلة؛ إن لم يصل من المسار نقرأه من تفاصيل المتجر.
  Future<void> _resolveStoreId() async {
    if (storeId.isNotEmpty || storeSlug.isEmpty) return;
    try {
      final detail = await _stores.detail(storeSlug);
      storeId = detail.store.id;
    } catch (_) {
      // فشل الجلب يُعالَج عند الإضافة للسلة من صفحة المنتج.
    }
  }

  /// فشل الأقسام لا يُسقط الشاشة: المنتجات تُعرض وحدها بلا مرشّحات.
  Future<void> loadCategories() async {
    try {
      categories.assignAll(await _repository.categories(storeSlug));
    } catch (_) {
      // متعمّد: شريط الأقسام ليس شرطاً لعرض المنتجات.
    }
  }

  Future<void> load({bool refresh = false}) async {
    final requestId = ++_requestId;
    error.value = null;
    if (refresh || products.isEmpty) isFirstLoad.value = true;
    isLoadingMore.value = false;

    try {
      final page = await _repository.products(
        storeSlug,
        page: 1,
        pageSize: pageSize,
        category: selectedCategory.value,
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
        storeSlug,
        page: nextPage,
        pageSize: pageSize,
        category: selectedCategory.value,
      );
      if (requestId != _requestId) return;
      products.addAll(page.results);
      _page = nextPage;
      hasMore.value = page.hasMore;
    } catch (_) {
      // فشل «المزيد» لا يمسّ المعروض؛ السحب للأسفل يعيد المحاولة.
    } finally {
      if (requestId == _requestId) isLoadingMore.value = false;
    }
  }

  /// `''` يعني «كل المنتجات».
  void selectCategory(String slug) {
    if (selectedCategory.value == slug) return;
    selectedCategory.value = slug;
    load(refresh: true);
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    if (scrollController.position.extentAfter > 400) return;
    loadMore();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }
}
