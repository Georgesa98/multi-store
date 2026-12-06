import 'package:get/get.dart';

import '../../features/account/bindings/account_bindings.dart';
import '../../features/account/views/profile_edit_view.dart';
import '../../features/addresses/bindings/address_bindings.dart';
import '../../features/addresses/views/address_form_view.dart';
import '../../features/addresses/views/addresses_view.dart';
import '../../features/auth/bindings/auth_bindings.dart';
import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/password_reset_confirm_view.dart';
import '../../features/auth/views/password_reset_request_view.dart';
import '../../features/auth/views/register_view.dart';
import '../../features/account/views/password_change_view.dart';
import '../../features/catalog/bindings/catalog_bindings.dart';
import '../../features/catalog/views/catalog_view.dart';
import '../../features/catalog/views/product_detail_view.dart';
import '../../features/checkout/bindings/checkout_bindings.dart';
import '../../features/checkout/views/checkout_success_view.dart';
import '../../features/checkout/views/checkout_view.dart';
import '../../features/notifications/bindings/notifications_bindings.dart';
import '../../features/notifications/views/notifications_view.dart';
import '../../features/orders/bindings/orders_bindings.dart';
import '../../features/orders/views/order_detail_view.dart';
import '../../features/shell/bindings/shell_binding.dart';
import '../../features/shell/views/main_shell_view.dart';
import '../../features/splash/bindings/splash_binding.dart';
import '../../features/splash/views/splash_view.dart';
import '../../features/stores/bindings/stores_bindings.dart';
import '../../features/stores/views/store_detail_view.dart';
import '../../features/stores/views/store_reviews_view.dart';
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
      name: AppRoutes.passwordReset,
      page: () => const PasswordResetRequestView(),
      binding: PasswordResetRequestBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.passwordResetConfirm,
      page: () => const PasswordResetConfirmView(),
      binding: PasswordResetConfirmBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.shell,
      page: () => const MainShellView(),
      binding: ShellBinding(),
      transition: Transition.fadeIn,
    ),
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
    GetPage(
      name: AppRoutes.storeReviews,
      page: () => const StoreReviewsView(),
      binding: StoreReviewsBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.checkoutSuccess,
      page: () => const CheckoutSuccessView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.checkout,
      page: () => const CheckoutView(),
      binding: CheckoutBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.orderDetail,
      page: () => const OrderDetailView(),
      binding: OrderDetailBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.addressForm,
      page: () => const AddressFormView(),
      binding: AddressFormBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.addresses,
      page: () => const AddressesView(),
      binding: AddressesBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.profileEdit,
      page: () => const ProfileEditView(),
      binding: ProfileEditBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.passwordChange,
      page: () => const PasswordChangeView(),
      binding: PasswordChangeBinding(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}