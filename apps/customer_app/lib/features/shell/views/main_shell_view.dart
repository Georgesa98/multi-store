import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../account/views/account_view.dart';
import '../../cart/views/cart_view.dart';
import '../../orders/views/orders_view.dart';
import '../../stores/views/stores_view.dart';
import '../controllers/shell_controller.dart';
import '../widgets/shell_bottom_nav.dart';
import '../widgets/shell_tab_page.dart';

/// الهيكل الرئيسي: أربعة تبويبات تبقى حيّة في [IndexedStack].
class MainShellView extends GetView<ShellController> {
  const MainShellView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: controller.pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          ShellTabPage(child: StoresView()),
          ShellTabPage(child: CartView()),
          ShellTabPage(child: OrdersView()),
          ShellTabPage(child: AccountView()),
        ],
      ),
      bottomNavigationBar: const ShellBottomNav(),
    );
  }
}