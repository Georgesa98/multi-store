import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../shell/widgets/shell_scaffold.dart';
import '../../shell/controllers/shell_controller.dart';
import '../controllers/checkout_controller.dart';
import '../models/checkout.dart';
import '../utils/checkout_problem_text.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    return ShellScaffold(
      appBar: AppBar(title: const Text('إتمام الطلب')),
      body: Obx(() {
        if (controller.storeIds.isEmpty) {
          return EmptyState(
            icon: Icons.shopping_bag_outlined,
            title: 'السلة فارغة',
            message: 'أضف منتجات من المتاجر قبل إتمام الطلب.',
            action: FilledButton(
              onPressed: () => Get.back(),
              child: const Text('العودة للسلة'),
            ),
          );
        }

        if (controller.loadingAddresses.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final error = controller.error.value;
        if (controller.addresses.isEmpty) {
          return EmptyState(
            icon: Icons.location_on_outlined,
            title: 'لا توجد عناوين',
            message:
                'أضف عنوان توصيل مع إحداثيات (خط العرض والطول) لحساب رسوم التوصيل.',
            action: FilledButton.icon(
              onPressed: () => Get.toNamed(AppRoutes.addressForm),
              icon: const Icon(Icons.add),
              label: const Text('إضافة عنوان'),
            ),
          );
        }

        final preview = controller.preview.value;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'عنوان التوصيل',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                TextButton(
                  onPressed: controller.goToAddresses,
                  child: const Text('إدارة العناوين'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...controller.addresses.map((address) {
              final selected = controller.selectedAddressId.value == address.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => controller.selectAddress(address.id),
                  borderRadius: BorderRadius.circular(14),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? AppColors.cyanInk
                            : Theme.of(context).colorScheme.outlineVariant,
                        width: selected ? 1.6 : 1,
                      ),
                      color: selected
                          ? AppColors.cyanSoft.withValues(alpha: 0.35)
                          : Theme.of(context).colorScheme.surface,
                    ),
                    child: RadioListTile<String>(
                      value: address.id,
                      groupValue: controller.selectedAddressId.value,
                      onChanged: (value) {
                        if (value != null) controller.selectAddress(value);
                      },
                      title: Text(
                        address.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(address.subtitle),
                      secondary: address.isDefault
                          ? const Chip(
                              label: Text('افتراضي'),
                              visualDensity: VisualDensity.compact,
                            )
                          : null,
                    ),
                  ),
                ),
              );
            }),
            if (controller.selectedAddress != null &&
                !controller.selectedAddress!.hasCoordinates)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'هذا العنوان بلا إحداثيات — عدّله قبل الدفع.',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'ملخص المتاجر',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            if (controller.loadingPreview.value)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (preview == null && error != null)
              AppErrorView(message: error, onRetry: controller.loadPreview)
            else if (preview != null) ...[
              if (preview.problems.isNotEmpty)
                _ProblemsBanner(
                  preview: preview,
                  onFixAddresses: controller.goToAddresses,
                  onBackToCart: () {
                    Get.find<ShellController>().select(1);
                    Get.back();
                  },
                ),
              for (final row in preview.stores)
                _StoreQuoteCard(
                  quote: row,
                  onBackToCart: () {
                    Get.find<ShellController>().select(1);
                    Get.back();
                  },
                ),
              const SizedBox(height: 12),
              _GrandTotalCard(preview: preview),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: controller.notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'ملاحظة للمتجر (اختياري)',
              ),
            ),
            const SizedBox(height: 18),
            Obx(
              () => FilledButton(
                onPressed: controller.submitting.value ||
                        preview == null ||
                        !preview.canCheckout
                    ? null
                    : controller.submit,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: AppColors.midnight,
                ),
                child: controller.submitting.value
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('تأكيد الطلب والدفع عند الاستلام'),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _ProblemsBanner extends StatelessWidget {
  const _ProblemsBanner({
    required this.preview,
    required this.onFixAddresses,
    required this.onBackToCart,
  });

  final CheckoutPreview preview;
  final VoidCallback onFixAddresses;
  final VoidCallback onBackToCart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unique = <String>{};
    final items = <CheckoutProblemText>[];
    for (final row in preview.stores) {
      final currency = currencyLabel(row.currency);
      for (final raw in row.problems) {
        if (!unique.add(raw)) continue;
        items.add(
          CheckoutProblemText.fromApi(
            raw,
            cartSubtotal: row.subtotal,
            currencyLabel: currency,
          ),
        );
      }
    }
    for (final raw in preview.problems) {
      if (!unique.add(raw)) continue;
      items.add(CheckoutProblemText.fromApi(raw));
    }

    CheckoutProblemKind? primaryKind;
    for (final item in items) {
      if (item.kind != CheckoutProblemKind.other) {
        primaryKind = item.kind;
        break;
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'لا يمكن إتمام الطلب بعد',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            for (final item in items) ...[
              Text(
                item.message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (item.hint != null) ...[
                const SizedBox(height: 4),
                Text(
                  item.hint!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
              ],
              const SizedBox(height: 10),
            ],
            if (primaryKind == CheckoutProblemKind.minOrder)
              FilledButton.tonal(
                onPressed: onBackToCart,
                child: const Text('العودة للسلة وزيادة الطلب'),
              )
            else if (primaryKind == CheckoutProblemKind.missingCoordinates)
              FilledButton.tonal(
                onPressed: onFixAddresses,
                child: const Text('تعديل العناوين'),
              )
            else if (primaryKind == CheckoutProblemKind.noCoverage)
              FilledButton.tonal(
                onPressed: onFixAddresses,
                child: const Text('تغيير عنوان التوصيل'),
              ),
          ],
        ),
      ),
    );
  }
}

class _StoreQuoteCard extends StatelessWidget {
  const _StoreQuoteCard({
    required this.quote,
    required this.onBackToCart,
  });

  final CheckoutStoreQuote quote;
  final VoidCallback onBackToCart;

  @override
  Widget build(BuildContext context) {
    final currency = currencyLabel(quote.currency);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              quote.store.name,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 8),
            _Row('المنتجات', formatMoney(quote.subtotal, currency: currency)),
            _Row('التوصيل', formatMoney(quote.deliveryFee, currency: currency)),
            if ((double.tryParse(quote.discountTotal) ?? 0) > 0)
              _Row(
                'خصم',
                '− ${formatMoney(quote.discountTotal, currency: currency)}',
              ),
            const Divider(height: 16),
            _Row(
              'إجمالي المتجر',
              formatMoney(quote.total, currency: currency),
              bold: true,
            ),
            if (quote.problems.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (final raw in quote.problems)
                _StoreProblemNote(
                  text: CheckoutProblemText.fromApi(
                    raw,
                    cartSubtotal: quote.subtotal,
                    currencyLabel: currency,
                  ),
                ),
              if (quote.problems.any((p) =>
                  CheckoutProblemText.fromApi(
                    p,
                    cartSubtotal: quote.subtotal,
                    currencyLabel: currency,
                  ).kind ==
                  CheckoutProblemKind.minOrder))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextButton(
                    onPressed: onBackToCart,
                    child: const Text('زِد منتجات هذا المتجر'),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StoreProblemNote extends StatelessWidget {
  const _StoreProblemNote({required this.text});

  final CheckoutProblemText text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text.message,
        style: TextStyle(color: color, fontSize: 13, height: 1.35),
      ),
    );
  }
}

class _GrandTotalCard extends StatelessWidget {
  const _GrandTotalCard({required this.preview});

  final CheckoutPreview preview;

  @override
  Widget build(BuildContext context) {
    final currency = preview.stores.isNotEmpty
        ? currencyLabel(preview.stores.first.currency)
        : 'ل.س';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.midnight, Color(0xFF1A3F6B)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.payments_outlined, color: AppColors.cyan),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'الإجمالي الكلي',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          Text(
            formatMoney(preview.grandTotal, currency: currency),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.cyan,
                  fontWeight: FontWeight.w800,
                ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            value,
            style: TextStyle(
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}