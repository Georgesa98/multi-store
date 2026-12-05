import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/controllers/session_controller.dart';
import '../../shell/controllers/shell_controller.dart';
import '../controllers/cart_session_controller.dart';
import '../models/cart.dart';
import '../widgets/cart_store_card.dart';

/// تبويب السلة: سلّة لكل متجر قبل الدفع الموحّد.
class CartView extends StatefulWidget {
  const CartView({super.key});

  @override
  State<CartView> createState() => _CartViewState();
}

class _CartViewState extends State<CartView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  void _reload() {
    final session = Get.find<SessionController>();
    if (session.currentUser.value != null) {
      unawaited(Get.find<CartSessionController>().load());
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();

    return Obx(() {
      if (session.currentUser.value == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('السلة')),
          body: EmptyState(
            icon: Icons.shopping_bag_outlined,
            title: 'سجّل الدخول',
            message: 'أنشئ حساباً أو ادخل لحفظ السلال من عدة متاجر.',
            action: FilledButton(
              onPressed: () => Get.toNamed(AppRoutes.login),
              child: const Text('تسجيل الدخول'),
            ),
          ),
        );
      }

      return const _SignedInCartScaffold();
    });
  }
}

/// نفس نمط [StoresView]: Scaffold ثابت و [GetBuilder] على الجسم.
class _SignedInCartScaffold extends StatelessWidget {
  const _SignedInCartScaffold();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('السلة'),
        actions: [
          GetBuilder<CartSessionController>(
            builder: (cart) {
              if (cart.isLoading.value) {
                return const Padding(
                  padding: EdgeInsetsDirectional.only(end: 16),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              return IconButton(
                tooltip: 'تحديث',
                onPressed: cart.load,
                icon: const Icon(Icons.refresh_rounded),
              );
            },
          ),
        ],
      ),
      body: GetBuilder<CartSessionController>(
        builder: (cart) {
          final snapshot = List<CustomerCart>.from(cart.carts);
          final active = snapshot
              .where((c) => c.itemCount > 0)
              .toList(growable: false);
          final error = cart.error.value;
          final loading = cart.isLoading.value;
          final waitingFirst =
              cart.isFirstLoad.value && active.isEmpty && loading;

          if (error != null && active.isEmpty) {
            return RefreshIndicator(
              onRefresh: cart.load,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: AppErrorView(message: error, onRetry: cart.load),
                  ),
                ],
              ),
            );
          }

          if (waitingFirst) {
            return const Center(child: CircularProgressIndicator());
          }

          if (active.isEmpty) {
            return RefreshIndicator(
              onRefresh: cart.load,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.shopping_bag_outlined,
                      title: 'سلتك فارغة',
                      message: 'تصفّح المتاجر وأضف منتجاتك المفضّلة.',
                      action: FilledButton.icon(
                        onPressed: () => Get.find<ShellController>().select(0),
                        icon: const Icon(Icons.storefront_outlined),
                        label: const Text('تصفّح المتاجر'),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          final theme = Theme.of(context);
          final itemCount =
              active.fold<int>(0, (sum, c) => sum + c.itemCount);
          var grand = 0.0;
          for (final row in active) {
            grand += double.tryParse(row.total.trim()) ?? 0;
          }
          final grandTotal = grand.toStringAsFixed(2);

          return RefreshIndicator(
            onRefresh: cart.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
              children: [
                _SummaryHeader(
                  storeCount: active.length,
                  itemCount: itemCount,
                  grandTotal: grandTotal,
                ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Card(
                      color: theme.colorScheme.surfaceContainerLow,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline,
                              color: AppColors.cyanInk,
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(error)),
                            TextButton(
                              onPressed: cart.load,
                              child: const Text('أعد المحاولة'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    'سلال المتاجر',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                for (final row in active)
                  CartStoreCard(cart: row, currency: 'ل.س'),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: FilledButton.icon(
                    onPressed: () => Get.toNamed(AppRoutes.checkout),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      backgroundColor: AppColors.midnight,
                    ),
                    icon: const Icon(Icons.shopping_cart_checkout_outlined),
                    label: const Text('إتمام الطلب والدفع عند الاستلام'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({
    required this.storeCount,
    required this.itemCount,
    required this.grandTotal,
  });

  final int storeCount;
  final int itemCount;
  final String grandTotal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.midnight, Color(0xFF1A3F6B)],
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x280B1F33),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.cyan.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.shopping_bag_rounded,
                    color: AppColors.cyan,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'ملخص السلة',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _StatChip(label: 'المتاجر', value: '$storeCount'),
                const SizedBox(width: 10),
                _StatChip(label: 'القطع', value: '$itemCount'),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'الإجمالي التقريبي',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.white.withValues(alpha: 0.75),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatMoney(grandTotal, currency: 'ل.س'),
              style: theme.textTheme.headlineSmall?.copyWith(
                color: AppColors.cyan,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.white.withValues(alpha: 0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.white.withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}