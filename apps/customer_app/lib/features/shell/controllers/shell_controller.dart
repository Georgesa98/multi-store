import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../auth/controllers/session_controller.dart';
import '../../cart/controllers/cart_session_controller.dart';
import '../../orders/controllers/orders_controller.dart';

/// يملك التبويب المفتوح في الشريط السفلي.
class ShellController extends GetxController {
  final index = 0.obs;
  late final PageController pageController;

  @override
  void onInit() {
    super.onInit();
    pageController = PageController();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void select(int value) {
    _dismissSnackBars();
    _popToShellIfNeeded();
    if (value == index.value) return;
    index.value = value;
    _jumpToTab(value);
    if (value == 1) {
      final session = Get.find<SessionController>();
      if (session.isSignedIn) {
        // بعد الرجوع من مسار المتجر نحدّث السلة حتى يتزامن الجسم مع الشارة.
        unawaited(Get.find<CartSessionController>().load());
      }
    }
    if (value == 2) {
      final session = Get.find<SessionController>();
      if (session.isSignedIn && Get.isRegistered<OrdersController>()) {
        Get.find<OrdersController>().load(refresh: true);
      }
    }
  }

  void _jumpToTab(int value) {
    void jump() {
      if (!pageController.hasClients) return;
      pageController.jumpToPage(value);
    }

    jump();
    if (!pageController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) => jump());
    }
  }

  void _dismissSnackBars() {
    final context = Get.context;
    if (context == null) return;
    ScaffoldMessenger.of(context).clearSnackBars();
  }

  void _popToShellIfNeeded() {
    if (Get.currentRoute == AppRoutes.shell) return;
    var onShell = false;
    Get.until((route) {
      onShell = route.settings.name == AppRoutes.shell;
      return onShell || route.isFirst;
    });
    if (!onShell) {
      Get.offAllNamed(AppRoutes.shell);
    }
  }
}
