import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../shell/widgets/shell_scaffold.dart';
import '../controllers/store_detail_controller.dart';
import '../models/store_public.dart';
import '../widgets/delivery_quote_panel.dart';
import '../widgets/store_avatar.dart';

class StoreDetailView extends GetView<StoreDetailController> {
  const StoreDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return ShellScaffold(
      appBar: AppBar(
        title: Obx(
          () => Text(
            controller.detail.value?.store.name ?? 'المتجر',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final error = controller.error.value;
        final detail = controller.detail.value;
        if (error != null || detail == null) {
          return AppErrorView(
            message: error ?? 'تعذّر تحميل المتجر.',
            onRetry: controller.load,
          );
        }

        return _DetailBody(detail: detail);
      }),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.detail});

  final StoreDetail detail;

  @override
  Widget build(BuildContext context) {
    final store = detail.store;
    final hours = [...detail.openingHours]..sort((a, b) => a.weekday.compareTo(b.weekday));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StoreAvatar(store: store, size: 72),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    store.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        store.isOpen ? Icons.check_circle_outline : Icons.schedule,
                        size: 16,
                        color: store.isOpen
                            ? AppColors.cyanInk
                            : Theme.of(context).colorScheme.outline,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        store.isOpen ? 'مفتوح الآن' : 'مغلق الآن',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: store.isOpen
                              ? AppColors.cyanInk
                              : Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                  if (store.addressText.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      store.addressText,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (store.description.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(store.description),
        ],
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => Get.toNamed(
            AppRoutes.storeReviewsOf(store.slug),
            parameters: {
              'slug': store.slug,
              'name': store.name,
            },
          ),
          icon: const Icon(Icons.rate_review_outlined),
          label: const Text('تقييمات العملاء'),
        ),
        const SizedBox(height: 14),
        DeliveryQuotePanel(
          storeSlug: store.slug,
          currencyCode: store.currency,
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.midnight,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () => Get.toNamed(
              AppRoutes.catalogOf(store.slug),
              parameters: {
                'slug': store.slug,
                'store': store.id,
                'name': store.name,
                'currency': store.currency,
              },
            ),
            icon: const Icon(Icons.storefront_rounded),
            label: const Text('تصفح المتجر'),
          ),
        ),
        if (detail.phone.isNotEmpty) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.phone_outlined, size: 18),
              const SizedBox(width: 8),
              Text(detail.phone),
            ],
          ),
        ],
        if (hours.isNotEmpty) ...[
          const SizedBox(height: 24),
          _Section(
            title: 'ساعات العمل',
            child: Column(
              children: [
                for (final entry in hours)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(child: Text(entry.weekdayName)),
                        Text(
                          entry.label,
                          style: TextStyle(
                            color: entry.isClosed
                                ? Theme.of(context).colorScheme.outline
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (detail.deliveryCompanies.isNotEmpty) ...[
          const SizedBox(height: 16),
          _Section(
            title: 'التوصيل عبر',
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final company in detail.deliveryCompanies)
                  Chip(
                    avatar: const Icon(Icons.delivery_dining, size: 18),
                    label: Text(company.name),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(padding: const EdgeInsets.all(14), child: child),
        ),
      ],
    );
  }
}
