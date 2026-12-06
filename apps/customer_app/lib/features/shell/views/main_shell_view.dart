import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../account/views/account_view.dart';
import '../../cart/views/cart_view.dart';
import '../../orders/views/orders_view.dart';
import '../../stores/views/stores_view.dart';
import '../controllers/shell_controller.dart';
import '../widgets/shell_bottom_nav.dart';
import '../widgets/shell_tab_page.dart';

/// الهيكل الرئيسي: تبويب واحد ظاهر في كل مرة (قيود كاملة — لا شاشة بيضاء).
class MainShellView extends GetView<ShellController> {
  const MainShellView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final tab = controller.index.value;
      final body = switch (tab) {
        0 => const ShellTabPage(child: StoresView()),
        1 => const ShellTabPage(child: CartView()),
        2 => const ShellTabPage(child: OrdersView()),
        3 => const ShellTabPage(child: AccountView()),
        _ => const ShellTabPage(child: StoresView()),
      };

      return Scaffold(
        resizeToAvoidBottomInset: true,
        body: body,
        bottomNavigationBar: const ShellBottomNav(),
      );
    });
  }
}