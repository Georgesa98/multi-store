import 'package:get/get.dart';

import '../../features/auth/bindings/auth_bindings.dart';
import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/register_view.dart';
import '../../features/catalog/bindings/catalog_bindings.dart';
import '../../features/catalog/views/catalog_view.dart';
import '../../features/catalog/views/product_detail_view.dart';
import '../../features/shell/bindings/shell_binding.dart';
import '../../features/shell/views/main_shell_view.dart';
import '../../features/splash/bindings/splash_binding.dart';
import '../../features/splash/views/splash_view.dart';
import '../../features/stores/bindings/stores_bindings.dart';
import '../../features/stores/views/store_detail_view.dart';
import 'app_routes.dart';

/// جدول المسارات. كل صفحة تُعرَّف مرة واحدة مع binding خاص بها.
class AppPages {
  static final pages = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterView(),
      binding: RegisterBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.shell,
      page: () => const MainShellView(),
      binding: ShellBinding(),
      transition: Transition.fadeIn,
    ),
    // المسارات الأطول أولاً: مطابقة المسار في GetX لا يجب أن تلتقط
    // `/stores/:slug` كتالوجَ المتجر.
    GetPage(
      name: AppRoutes.productDetail,
      page: () => const ProductDetailView(),
      binding: ProductDetailBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.catalog,
      page: () => const CatalogView(),
      binding: CatalogBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.storeDetail,
      page: () => const StoreDetailView(),
      binding: StoreDetailBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}
