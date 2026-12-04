import 'dart:async';

import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/error_messages.dart';
import '../../auth/controllers/session_controller.dart';
import '../../cart/controllers/cart_session_controller.dart';
import '../../stores/repositories/store_repository.dart';
import '../models/product.dart';
import '../repositories/catalog_repository.dart';

/// صفحة منتج واحد داخل متجر.
class ProductDetailController extends GetxController {
  ProductDetailController(
    this._repository,
    this._stores,
    this._cart,
    this._session,
    this.storeSlug,
    this.storeId,
    this.productSlug,
    this.currencyCode,
  );

  final CatalogRepository _repository;
  final StoreRepository _stores;
  final CartSessionController _cart;
  final SessionController _session;
  final String storeSlug;
  String storeId;
  final String productSlug;
  final String currencyCode;

  final detail = Rxn<ProductDetail>();
  final isLoading = true.obs;
  final error = RxnString();
  final selectedVariantId = ''.obs;
  final quantity = 1.obs;
  final toast = RxnString();
  final toastSuccess = true.obs;

  Timer? _toastTimer;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    _toastTimer?.cancel();
    super.onClose();
  }

  void dismissToast() {
    _toastTimer?.cancel();
    toast.value = null;
  }

  void _showToast(
    String message, {
    bool success = true,
    Duration duration = const Duration(seconds: 2),
  }) {
    _toastTimer?.cancel();
    toast.value = message;
    toastSuccess.value = success;
    _toastTimer = Timer(duration, dismissToast);
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      await _resolveStoreId();
      final loaded = await _repository.product(storeSlug, productSlug);
      detail.value = loaded;
      _pickDefaultVariant(loaded);
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _resolveStoreId() async {
    if (storeId.isNotEmpty || storeSlug.isEmpty) return;
    try {
      final detail = await _stores.detail(storeSlug);
      storeId = detail.store.id;
    } catch (_) {
      // يُذكر المستخدم عند الإضافة للسلة إن بقي المعرّف فارغاً.
    }
  }

  void _pickDefaultVariant(ProductDetail loaded) {
    final variants = loaded.variants.where((v) => v.isActive && v.inStock);
    if (variants.isEmpty) {
      selectedVariantId.value = '';
      return;
    }
    final current = selectedVariantId.value;
    if (current.isNotEmpty && variants.any((v) => v.id == current)) return;
    selectedVariantId.value = variants.first.id;
  }

  void selectVariant(String variantId) {
    selectedVariantId.value = variantId;
  }

  void incrementQuantity() {
    final max = _maxQuantity;
    if (quantity.value < max) quantity.value++;
  }

  void decrementQuantity() {
    if (quantity.value > 1) quantity.value--;
  }

  int get _maxQuantity {
    final variant = _selectedVariant;
    if (variant == null) return 99;
    if (variant.stockQty <= 0) return 1;
    return variant.stockQty > 99 ? 99 : variant.stockQty;
  }

  ProductVariant? get _selectedVariant {
    final loaded = detail.value;
    if (loaded == null) return null;
    final id = selectedVariantId.value;
    for (final variant in loaded.variants) {
      if (variant.id == id) return variant;
    }
    return null;
  }

  bool get canAddToCart {
    final loaded = detail.value;
    final variant = _selectedVariant;
    if (loaded == null || variant == null) return false;
    return loaded.product.isOrderable && variant.isActive && variant.inStock;
  }

  Future<void> addToCart() async {
    _toastTimer?.cancel();
    toast.value = null;

    if (!_session.isSignedIn) {
      Get.toNamed(AppRoutes.login);
      return;
    }

    if (storeId.isEmpty) {
      await _resolveStoreId();
    }
    if (storeId.isEmpty) {
      _showToast(
        'تعذّر تحديد المتجر. تحقق من الاتصال وحاول مجدداً.',
        success: false,
        duration: const Duration(seconds: 4),
      );
      return;
    }

    final variant = _selectedVariant;
    if (variant == null) {
      _showToast(
        'اختر خياراً متاحاً للمنتج.',
        success: false,
        duration: const Duration(seconds: 3),
      );
      return;
    }

    final message = await _cart.addToStore(
      storeId: storeId,
      variantId: variant.id,
      quantity: quantity.value,
    );
    if (message != null) {
      _showToast(message, success: false, duration: const Duration(seconds: 4));
      return;
    }

    _showToast('تمت الإضافة إلى السلة');
  }
}