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
class CartView extends GetView<CartSessionController> {
  const CartView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final session = Get.find<SessionController>();
      if (!session.isSignedIn) {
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

      final _ = controller.carts.length;
      final active = controller.activeCarts;
      final error = controller.error.value;
      final isLoading = controller.isLoading.value;
      final firstLoad = controller.isFirstLoad.value && active.isEmpty;

      return Scaffold(
        appBar: AppBar(
          title: const Text('السلة'),
          actions: [
            if (isLoading)
              const Padding(
                padding: EdgeInsetsDirectional.only(end: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              IconButton(
                tooltip: 'تحديث',
                onPressed: controller.load,
                icon: const Icon(Icons.refresh_rounded),
              ),
          ],
        ),
        body: SizedBox.expand(child: _buildContent(context, active, error, firstLoad)),
      );
    });
  }

  Widget _buildContent(
    BuildContext context,
    List<CustomerCart> active,
    String? error,
    bool firstLoad,
  ) {
    if (error != null && active.isEmpty) {
      return RefreshIndicator(
        onRefresh: controller.load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: AppErrorView(message: error, onRetry: controller.load),
            ),
          ],
        ),
      );
    }

    if (firstLoad) {
      return const Center(child: CircularProgressIndicator());
    }

    if (active.isEmpty) {
      return RefreshIndicator(
        onRefresh: controller.load,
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

    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
        children: [
          _SummaryHeader(
            storeCount: active.length,
            itemCount: controller.totalItems,
            grandTotal: controller.grandTotal,
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: MaterialBanner(
                content: Text(error),
                leading: const Icon(Icons.info_outline, color: AppColors.cyanInk),
                actions: [
                  TextButton(
                    onPressed: controller.load,
                    child: const Text('أعد المحاولة'),
                  ),
                ],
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
          for (final cart in active)
            CartStoreCard(cart: cart, currency: 'ل.س'),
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