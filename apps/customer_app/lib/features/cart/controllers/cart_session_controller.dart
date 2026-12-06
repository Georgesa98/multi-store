import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../../auth/controllers/session_controller.dart';
import '../models/cart.dart';
import '../repositories/cart_repository.dart';

/// سلال العميل عبر التطبيق: التبويب، الشارة، وإضافة من صفحة المنتج.
class CartSessionController extends GetxController {
  CartSessionController(this._repository, this._session);

  final CartRepository _repository;
  final SessionController _session;

  final carts = <CustomerCart>[].obs;
  final isLoading = false.obs;
  final isFirstLoad = true.obs;
  final error = RxnString();
  final lineBusy = <String, bool>{}.obs;
  final adding = false.obs;

  /// سلال فيها منتجات فعلاً — نتجاهل القشور الفارغة التي يعيدها الخادم.
  List<CustomerCart> get activeCarts =>
      carts.where((cart) => cart.itemCount > 0).toList();

  int get totalItems =>
      activeCarts.fold(0, (sum, cart) => sum + cart.itemCount);

  String get grandTotal {
    var sum = 0.0;
    for (final cart in activeCarts) {
      sum += double.tryParse(cart.total.trim()) ?? 0;
    }
    return sum.toStringAsFixed(2);
  }

  @override
  void onInit() {
    super.onInit();
    ever(_session.currentUser, (_) => _onSessionChanged());
    if (_session.isSignedIn) {
      load();
    } else {
      isFirstLoad.value = false;
    }
  }

  void _onSessionChanged() {
    if (_session.isSignedIn) {
      load();
    } else {
      carts.clear();
      isFirstLoad.value = false;
      error.value = null;
    }
  }

  Future<void> load() async {
    if (!_session.isSignedIn) return;

    isLoading.value = true;
    error.value = null;
    update();
    try {
      final page = await _repository.list();
      final populated = page.results.where((c) => c.itemCount > 0).toList();
      carts.assignAll(populated);
      carts.refresh();
      update();
      error.value = null;
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      isLoading.value = false;
      isFirstLoad.value = false;
      update();
    }
  }

  Future<String?> addToStore({
    required String storeId,
    required String variantId,
    int quantity = 1,
  }) async {
    if (!_session.isSignedIn) {
      return 'سجّل الدخول لإضافة منتجات إلى السلة.';
    }
    if (quantity < 1) {
      return 'الكمية يجب أن تكون 1 على الأقل.';
    }

    adding.value = true;
    try {
      final cart = await _repository.openCart(storeId);
      await _repository.addItem(
        cartId: cart.id,
        variantId: variantId,
        quantity: quantity,
      );
      // إعادة جلب السلة الكاملة فوراً — لا نعتمد على قائمة قد تتأخر.
      final refreshed = await _repository.openCart(storeId);
      _upsertCart(refreshed);
      await load();
      return null;
    } catch (exception) {
      return describeApiError(exception);
    } finally {
      adding.value = false;
    }
  }

  void _upsertCart(CustomerCart cart) {
    if (cart.itemCount <= 0) return;
    final index = carts.indexWhere((c) => c.id == cart.id);
    if (index >= 0) {
      carts[index] = cart;
    } else {
      carts.add(cart);
    }
    carts.removeWhere((c) => c.itemCount == 0);
    carts.refresh();
    update();
  }

  Future<void> incrementLine(CustomerCart cart, CartLine line) async {
    await _setQuantity(cart, line, line.quantity + 1);
  }

  Future<void> decrementLine(CustomerCart cart, CartLine line) async {
    if (line.quantity <= 1) {
      await _removeLine(cart, line);
      return;
    }
    await _setQuantity(cart, line, line.quantity - 1);
  }

  Future<void> removeLine(CustomerCart cart, CartLine line) async {
    await _removeLine(cart, line);
  }

  Future<void> _setQuantity(
    CustomerCart cart,
    CartLine line,
    int quantity,
  ) async {
    final key = line.id;
    lineBusy[key] = true;
    lineBusy.refresh();
    try {
      await _repository.setItemQuantity(
        cartId: cart.id,
        itemId: line.id,
        quantity: quantity,
      );
      await load();
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      lineBusy.remove(key);
      lineBusy.refresh();
    }
  }

  Future<void> _removeLine(CustomerCart cart, CartLine line) async {
    final key = line.id;
    lineBusy[key] = true;
    lineBusy.refresh();
    try {
      await _repository.removeItem(cartId: cart.id, itemId: line.id);
      await load();
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      lineBusy.remove(key);
      lineBusy.refresh();
    }
  }

  bool isLineBusy(String itemId) => lineBusy[itemId] == true;

  final couponBusy = <String, bool>{}.obs;

  Future<String?> applyCoupon(CustomerCart cart, String code) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) return 'أدخل رمز الكوبون.';
    couponBusy[cart.id] = true;
    couponBusy.refresh();
    try {
      final updated = await _repository.applyCoupon(cartId: cart.id, code: trimmed);
      _upsertCart(updated);
      await load();
      return null;
    } catch (exception) {
      return describeApiError(exception);
    } finally {
      couponBusy.remove(cart.id);
      couponBusy.refresh();
    }
  }

  Future<String?> removeCoupon(CustomerCart cart) async {
    couponBusy[cart.id] = true;
    couponBusy.refresh();
    try {
      await _repository.removeCoupon(cart.id);
      await load();
      return null;
    } catch (exception) {
      return describeApiError(exception);
    } finally {
      couponBusy.remove(cart.id);
      couponBusy.refresh();
    }
  }

  Future<String?> clearStoreCart(CustomerCart cart) async {
    try {
      await _repository.clearCart(cart.id);
      await load();
      return null;
    } catch (exception) {
      return describeApiError(exception);
    }
  }

  bool isCouponBusy(String cartId) => couponBusy[cartId] == true;
}