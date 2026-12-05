import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../cart/controllers/cart_session_controller.dart';
import '../../notifications/controllers/notification_badge_controller.dart';
import '../controllers/shell_controller.dart';

/// الشريط السفلي الموحّد — يظهر في الصفحة الرئيسية ومسار التصفّح.
class ShellBottomNav extends GetView<ShellController> {
  const ShellBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 12,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Obx(
          () => NavigationBar(
            elevation: 0,
            height: 64,
            backgroundColor: Colors.transparent,
            selectedIndex: controller.index.value,
            onDestinationSelected: controller.select,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'المتاجر',
              ),
              NavigationDestination(
                icon: _CartNavIcon(selected: controller.index.value == 1),
                selectedIcon: const _CartNavIcon(
                  selected: true,
                  showSelectedIcon: true,
                ),
                label: 'السلة',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'طلباتي',
              ),
              NavigationDestination(
                icon: _AccountNavIcon(selected: controller.index.value == 3),
                selectedIcon: const _AccountNavIcon(
                  selected: true,
                  showSelectedIcon: true,
                ),
                label: 'حسابي',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountNavIcon extends StatelessWidget {
  const _AccountNavIcon({
    required this.selected,
    this.showSelectedIcon = false,
  });

  final bool selected;
  final bool showSelectedIcon;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      showSelectedIcon ? Icons.person : Icons.person_outline,
    );
    if (!Get.isRegistered<NotificationBadgeController>()) return icon;
    return Obx(() {
      final count = Get.find<NotificationBadgeController>().count.value;
      if (count <= 0) return icon;
      final label = count >= 99 ? '99+' : '$count';
      return Badge(label: Text(label), child: icon);
    });
  }
}

class _CartNavIcon extends StatelessWidget {
  const _CartNavIcon({
    required this.selected,
    this.showSelectedIcon = false,
  });

  final bool selected;
  final bool showSelectedIcon;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      showSelectedIcon ? Icons.shopping_bag : Icons.shopping_bag_outlined,
    );

    return GetBuilder<CartSessionController>(
      builder: (cart) {
        final count = cart.totalItems;
        if (count <= 0) return icon;
        return Badge(
          isLabelVisible: count > 0,
          label: Text('$count'),
          child: icon,
        );
      },
    );
  }
}