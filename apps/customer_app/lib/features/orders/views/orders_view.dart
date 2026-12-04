import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/controllers/session_controller.dart';
import '../controllers/orders_controller.dart';
import '../widgets/order_card.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();

    return Obx(() {
      if (!session.isSignedIn) {
        return Scaffold(
          appBar: AppBar(title: const Text('طلباتي')),
          body: EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'سجّل الدخول',
            message: 'ادخل لحسابك لمتابعة طلباتك.',
            action: FilledButton(
              onPressed: () => Get.toNamed(AppRoutes.login),
              child: const Text('تسجيل الدخول'),
            ),
          ),
        );
      }

      return Scaffold(
        appBar: AppBar(
          title: const Text('طلباتي'),
          actions: [
            IconButton(
              tooltip: 'تحديث',
              onPressed: () => controller.load(refresh: true),
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: Obx(() {
          final error = controller.error.value;

          if (error != null && controller.orders.isEmpty) {
            return AppErrorView(
              message: error,
              onRetry: () => controller.load(refresh: true),
            );
          }

          if (controller.isFirstLoad.value && controller.orders.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.orders.isEmpty) {
            return RefreshIndicator(
              onRefresh: () => controller.load(refresh: true),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 80),
                  EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'لا توجد طلبات',
                    message: 'ستظهر طلباتك هنا بعد إتمام أول عملية شراء.',
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => controller.load(refresh: true),
            child: ListView.separated(
              controller: controller.scrollController,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount:
                  controller.orders.length + (controller.hasMore.value ? 1 : 0),
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index >= controller.orders.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  );
                }
                final order = controller.orders[index];
                return OrderCard(
                  order: order,
                  onTap: () => Get.toNamed(AppRoutes.orderDetailOf(order.id)),
                );
              },
            ),
          );
        }),
      );
    });
  }
}