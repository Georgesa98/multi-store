import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../auth/controllers/session_controller.dart';
import '../../cart/controllers/cart_session_controller.dart';
import '../../notifications/controllers/notification_badge_controller.dart';
import '../../orders/controllers/orders_controller.dart';

/// يملك التبويب المفتوح في الشريط السفلي.
class ShellController extends GetxController {
  final index = 0.obs;

  void select(int value) {
    _dismissSnackBars();
    _popToShellIfNeeded();

    final sameTab = value == index.value;
    if (!sameTab) {
      index.value = value;
    }

    _onTabSelected(value, refresh: sameTab);
  }

  void _onTabSelected(int value, {required bool refresh}) {
    if (value == 1) {
      final session = Get.find<SessionController>();
      if (session.currentUser.value != null) {
        unawaited(Get.find<CartSessionController>().load());
      }
      return;
    }
    if (value == 2 && !refresh) {
      final session = Get.find<SessionController>();
      if (session.currentUser.value != null && Get.isRegistered<OrdersController>()) {
        Get.find<OrdersController>().load(refresh: true);
      }
      return;
    }
    if (value == 3) {
      final session = Get.find<SessionController>();
      if (session.currentUser.value != null &&
          Get.isRegistered<NotificationBadgeController>()) {
        unawaited(Get.find<NotificationBadgeController>().refresh());
      }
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