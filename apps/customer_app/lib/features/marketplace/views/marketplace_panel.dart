import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../controllers/marketplace_controller.dart';
import '../widgets/marketplace_category_chips.dart';
import '../widgets/marketplace_product_card.dart';

/// جسم تبويب «منتجات» داخل شاشة الاكتشاف.
class MarketplacePanel extends GetView<MarketplaceController> {
  const MarketplacePanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Obx(
          () => MarketplaceCategoryChips(
            categories: controller.categories,
            selectedName: controller.selectedCategory.value,
            onSelect: controller.selectCategory,
          ),
        ),
        _Toolbar(),
        Expanded(
          child: Obx(() {
            final error = controller.error.value;

            if (error != null && controller.products.isEmpty) {
              return AppErrorView(
                message: error,
                onRetry: () => controller.load(refresh: true),
              );
            }

            if (controller.isFirstLoad.value && controller.products.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            if (controller.products.isEmpty) {
              return RefreshIndicator(
                onRefresh: controller.refreshAll,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 48),
                    EmptyState(
                      icon: Icons.shopping_bag_outlined,
                      title: 'لا توجد منتجات',
                      message:
                          'جرّب بحثاً آخر أو قسماً مختلفاً، أو اسحب للأسفل للتحديث.',
                    ),
                  ],
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: controller.refreshAll,
              child: GridView.builder(
                controller: controller.scrollController,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                physics: const AlwaysScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.58,
                ),
                itemCount: controller.products.length +
                    (controller.hasMore.value ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index >= controller.products.length) {
                    return const Center(
                      child: SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  }

                  final item = controller.products[index];
                  final store = item.store;
                  return MarketplaceProductCard(
                    item: item,
                    onTap: () => Get.toNamed(
                      AppRoutes.productDetailOf(store.slug, item.summary.slug),
                      parameters: {
                        'slug': store.slug,
                        'store': store.id,
                        'product': item.summary.slug,
                        'currency': 'SYP',
                      },
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _Toolbar extends GetView<MarketplaceController> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Obx(
              () => PopupMenuButton<MarketplaceOrdering>(
                tooltip: 'ترتيب النتائج',
                onSelected: controller.selectOrdering,
                itemBuilder: (context) => [
                  for (final option in MarketplaceOrdering.values)
                    PopupMenuItem(
                      value: option,
                      child: Text(option.label),
                    ),
                ],
                child: InputDecorator(
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.sort_rounded, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          controller.ordering.value.label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Obx(
            () => IconButton(
              tooltip: 'فلتر السعر',
              onPressed: () => _openPriceFilter(context),
              icon: Badge(
                isLabelVisible: controller.hasPriceFilter,
                smallSize: 8,
                child: const Icon(Icons.payments_outlined),
              ),
            ),
          ),
          Obx(
            () => FilterChip(
              label: const Text('متوفر'),
              selected: controller.inStockOnly.value,
              onSelected: controller.toggleInStockOnly,
              showCheckmark: false,
              labelStyle: theme.textTheme.labelLarge?.copyWith(
                fontWeight: controller.inStockOnly.value
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openPriceFilter(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return _PriceRangeSheet(
          initialMin: controller.minPrice.value,
          initialMax: controller.maxPrice.value,
          onClear: controller.clearPriceFilter,
          onApply: controller.applyPriceFilter,
        );
      },
    );
  }
}

class _PriceRangeSheet extends StatefulWidget {
  const _PriceRangeSheet({
    required this.initialMin,
    required this.initialMax,
    required this.onClear,
    required this.onApply,
  });

  final String initialMin;
  final String initialMax;
  final VoidCallback onClear;
  final void Function({required String min, required String max}) onApply;

  @override
  State<_PriceRangeSheet> createState() => _PriceRangeSheetState();
}

class _PriceRangeSheetState extends State<_PriceRangeSheet> {
  late final TextEditingController _minController;
  late final TextEditingController _maxController;

  @override
  void initState() {
    super.initState();
    _minController = TextEditingController(text: widget.initialMin);
    _maxController = TextEditingController(text: widget.initialMax);
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'نطاق السعر',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _minController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'من',
                    hintText: '5000',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _maxController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'إلى',
                    hintText: '50000',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    widget.onClear();
                    Navigator.pop(context);
                  },
                  child: const Text('مسح'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    widget.onApply(
                      min: _minController.text,
                      max: _maxController.text,
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('تطبيق'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}