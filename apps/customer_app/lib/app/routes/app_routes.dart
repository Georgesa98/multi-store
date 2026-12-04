/// أسماء المسارات. كل انتقال في التطبيق يمر من هنا.
abstract class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const shell = '/home';

  /// قالب المسار في [AppPages]. للتنقّل استخدم [storeDetailOf].
  static const storeDetail = '/stores/:slug';

  /// كتالوج المتجر. للتنقّل استخدم [catalogOf].
  static const catalog = '/stores/:slug/catalog';

  /// منتج واحد. للتنقّل استخدم [productDetailOf].
  static const productDetail = '/stores/:slug/products/:product';

  /// مسار جاهز للتنقّل — GetX لا يستبدل `:slug` من الوسائط وحسبها.
  static String storeDetailOf(String slug) =>
      '/stores/${Uri.encodeComponent(slug)}';

  static String catalogOf(String slug) =>
      '/stores/${Uri.encodeComponent(slug)}/catalog';

  static String productDetailOf(String slug, String product) =>
      '/stores/${Uri.encodeComponent(slug)}/products/${Uri.encodeComponent(product)}';

  static const addresses = '/addresses';
  static const addressForm = '/addresses/form';
  static const checkout = '/checkout';
  static const checkoutSuccess = '/checkout/success';
  static const orderDetail = '/orders/:id';

  static String orderDetailOf(String id) =>
      '/orders/${Uri.encodeComponent(id)}';

  static const profileEdit = '/account/profile';
  static const notifications = '/notifications';
}
