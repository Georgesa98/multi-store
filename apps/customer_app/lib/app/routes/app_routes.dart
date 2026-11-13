/// أسماء المسارات. كل انتقال في التطبيق يمر من هنا.
abstract class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const register = '/register';
  static const shell = '/home';

  /// يحتاج وسيطاً: `Get.toNamed(AppRoutes.storeDetail, parameters: {'slug': ...})`.
  static const storeDetail = '/stores/:slug';
}
