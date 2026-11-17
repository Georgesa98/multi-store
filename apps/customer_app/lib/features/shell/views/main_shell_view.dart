import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../account/views/account_view.dart';
import '../../stores/views/stores_view.dart';
import '../controllers/shell_controller.dart';
import 'coming_soon_view.dart';

/// الهيكل الرئيسي: أربعة تبويبات تبقى حيّة في [IndexedStack].
class MainShellView extends GetView<ShellController> {
  const MainShellView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.index.value,
          children: const [
            StoresView(),
            ComingSoonView(
              title: 'السلة',
              icon: Icons.shopping_bag_outlined,
              message: 'ستجد هنا سلالك من كل المتاجر، ويمكنك الدفع للجميع بخطوة واحدة.',
            ),
            ComingSoonView(
              title: 'طلباتي',
              icon: Icons.receipt_long_outlined,
              message: 'سجلّ طلباتك وحالة كل طلب وتتبّع المندوب سيظهر هنا.',
            ),
            AccountView(),
          ],
        ),
        // `SafeArea` سفلية: الشاشة تمتد تحت شريط التنقّل، فبدونها يقبع الشريط
        // فوق مؤشّر الإيماءات مباشرة.
        bottomNavigationBar: SafeArea(
          top: false,
          child: NavigationBar(
            selectedIndex: controller.index.value,
            onDestinationSelected: controller.select,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'المتاجر',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_bag_outlined),
                selectedIcon: Icon(Icons.shopping_bag),
                label: 'السلة',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'طلباتي',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'حسابي',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
