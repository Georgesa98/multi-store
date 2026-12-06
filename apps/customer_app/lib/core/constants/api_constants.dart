/// ثوابت الـ API ونقاط النهاية التي يستخدمها تطبيق العميل.
class ApiConstants {
  /// الخادم المنشور. هذا هو الافتراضي حتى يصل رابط الخادم الخاص بالفريق.
  static const productionBaseUrl =
      'https://multi-store.georgesalebe.me/api/v1/';

  /// العنوان المحلي للمحاكي. مشغّل Android لا يصل إلى `localhost`، لذلك
  /// يستخدم `10.0.2.2` الذي يشير إلى جهاز التطوير.
  static const localEmulatorBaseUrl = 'http://10.0.2.2:8000/api/v1/';

  /// تغيير العنوان عند التشغيل:
  /// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1/`
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: productionBaseUrl,
  );

  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 20);

  // ---------------------------------------------------------------------------
  // Auth
  // ---------------------------------------------------------------------------

  static const loginPath = 'auth/login/';
  static const registerPath = 'auth/register/';
  static const refreshPath = 'auth/refresh/';
  static const logoutPath = 'auth/logout/';
  static const mePath = 'auth/me/';
  static const passwordChangePath = 'auth/password/change/';
  static const passwordResetPath = 'auth/password/reset/';
  static const passwordResetConfirmPath = 'auth/password/reset/confirm/';

  // ---------------------------------------------------------------------------
  // Public catalog
  // ---------------------------------------------------------------------------

  static const storesPath = 'stores/';

  static String storePath(String slug) => 'stores/$slug/';

  /// الأقسام تُعيد مصفوفة بلا ترقيم: عددها صغير ومحدود لكل متجر.
  static String storeCategoriesPath(String storeSlug) =>
      'stores/$storeSlug/categories/';

  static String storeProductsPath(String storeSlug) =>
      'stores/$storeSlug/products/';

  static String storeProductPath(String storeSlug, String productSlug) =>
      'stores/$storeSlug/products/$productSlug/';

  static String storeDeliveryQuotePath(String slug) =>
      'stores/$slug/delivery-quote/';

  static String storeReviewsPath(String slug) => 'stores/$slug/reviews/';

  /// بحث منتجات عبر كل المتاجر (`GET products/`) وفهرس الأقسام (`GET categories/`).
  static const marketplaceProductsPath = 'products/';
  static const marketplaceCategoriesPath = 'categories/';

  // ---------------------------------------------------------------------------
  // Cart (جلسة مسجّل)
  // ---------------------------------------------------------------------------

  static const cartsPath = 'carts/';

  static String cartItemsPath(String cartId) => 'carts/$cartId/items/';

  static String cartItemPath(String cartId, String itemId) =>
      'carts/$cartId/items/$itemId/';

  static String cartClearPath(String cartId) => 'carts/$cartId/clear/';

  static String cartCouponPath(String cartId) => 'carts/$cartId/coupon/';

  // ---------------------------------------------------------------------------
  // Addresses
  // ---------------------------------------------------------------------------

  static const addressesPath = 'addresses/';

  static String addressPath(String id) => 'addresses/$id/';

  static String addressSetDefaultPath(String id) => 'addresses/$id/set-default/';

  // ---------------------------------------------------------------------------
  // Checkout & orders
  // ---------------------------------------------------------------------------

  static const checkoutPreviewPath = 'checkout/preview/';
  static const checkoutPath = 'checkout/';
  static const checkoutGroupsPath = 'checkout-groups/';

  static String checkoutGroupPath(String id) => 'checkout-groups/$id/';

  static const ordersPath = 'orders/';

  static String orderPath(String id) => 'orders/$id/';

  static String orderTimelinePath(String id) => 'orders/$id/timeline/';

  static String orderCancelPath(String id) => 'orders/$id/cancel/';

  static String orderWsTicketPath(String id) => 'orders/$id/ws-ticket/';

  static String orderItemReviewPath(String orderItemId) =>
      'order-items/$orderItemId/review/';

  // ---------------------------------------------------------------------------
  // Notifications
  // ---------------------------------------------------------------------------

  static const notificationsPath = 'notifications/';

  static String notificationReadPath(String id) => 'notifications/$id/read/';

  static const notificationsReadAllPath = 'notifications/read-all/';
}

