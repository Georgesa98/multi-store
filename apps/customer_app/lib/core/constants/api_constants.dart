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
}
