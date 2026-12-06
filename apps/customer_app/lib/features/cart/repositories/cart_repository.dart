import '../../../core/api/api_client.dart';
import '../../../core/api/pagination.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/json_read.dart';
import '../models/cart.dart';

/// سلال العميل: سلة لكل متجر.
class CartRepository {
  CartRepository(this._api);

  final ApiClient _api;

  Future<PageResult<CustomerCart>> list({int page = 1, int pageSize = 50}) {
    return _api.getPage<CustomerCart>(
      ApiConstants.cartsPath,
      query: {'page': page, 'page_size': pageSize},
      parse: CustomerCart.fromJson,
    );
  }

  /// يفتح السلة أو يعيد الموجودة (`200` / `201`).
  Future<CustomerCart> openCart(String storeId) async {
    final data = await _api.post(
      ApiConstants.cartsPath,
      data: {'store': storeId},
    );
    return CustomerCart.fromJson(readMap(data));
  }

  Future<CartLine> addItem({
    required String cartId,
    required String variantId,
    int quantity = 1,
  }) async {
    final data = await _api.post(
      ApiConstants.cartItemsPath(cartId),
      data: {'variant': variantId, 'quantity': quantity},
    );
    return CartLine.fromJson(readMap(data));
  }

  /// كمية `0` تحذف السطر وتعيد `204`.
  Future<CartLine?> setItemQuantity({
    required String cartId,
    required String itemId,
    required int quantity,
  }) async {
    final data = await _api.patch(
      ApiConstants.cartItemPath(cartId, itemId),
      data: {'quantity': quantity},
    );
    if (data == null) return null;
    if (data is! Map) return null;
    return CartLine.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> removeItem({
    required String cartId,
    required String itemId,
  }) {
    return _api.delete(ApiConstants.cartItemPath(cartId, itemId));
  }

  Future<void> clearCart(String cartId) {
    return _api.post(ApiConstants.cartClearPath(cartId));
  }

  Future<CustomerCart> applyCoupon({
    required String cartId,
    required String code,
  }) async {
    final data = await _api.post(
      ApiConstants.cartCouponPath(cartId),
      data: {'code': code.trim()},
    );
    return CustomerCart.fromJson(readMap(data));
  }

  Future<void> removeCoupon(String cartId) {
    return _api.delete(ApiConstants.cartCouponPath(cartId));
  }
}