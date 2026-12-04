import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../shell/widgets/shell_scaffold.dart';
import '../controllers/catalog_controller.dart';
import '../widgets/category_strip.dart';
import '../widgets/product_card.dart';

/// كتالوج متجر واحد: أقسام كمرشّح، ومنتجات بصفحات لا نهائية.
class CatalogView extends GetView<CatalogController> {
  const CatalogView({super.key});

  @override
  Widget build(BuildContext context) {
    final currency = currencyLabel(controller.currencyCode);

    return ShellScaffold(
      appBar: AppBar(
        title: Text(
          controller.storeName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Column(
        children: [
          Obx(() {
            if (controller.categories.isEmpty) return const SizedBox.shrink();
            return CategoryStrip(
              categories: controller.categories,
              selected: controller.selectedCategory.value,
              onSelect: controller.selectCategory,
            );
          }),
          Expanded(
            child: Obx(() {
              final error = controller.error.value;
              final products = controller.products;

              if (error != null && products.isEmpty) {
                return AppErrorView(
                  message: error,
                  onRetry: () => controller.load(refresh: true),
                );
              }

              if (controller.isFirstLoad.value && products.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (products.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () => controller.load(refresh: true),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 64),
                      EmptyState(
                        icon: Icons.local_mall_outlined,
                        title: controller.selectedCategory.value.isEmpty
                            ? 'لا توجد منتجات'
                            : 'لا يوجد شيء في هذا القسم',
                        message: controller.selectedCategory.value.isEmpty
                            ? 'هذا المتجر لم يضف منتجات بعد.'
                            : 'جرّب قسماً آخر، أو اسحب للأسفل للتحديث.',
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => controller.load(refresh: true),
                child: ListView.separated(
                  controller: controller.scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount:
                      products.length + (controller.hasMore.value ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index >= products.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      );
                    }

                    final product = products[index];
                    return ProductCard(
                      product: product,
                      currency: currency,
                      onTap: () => Get.toNamed(
                        AppRoutes.productDetailOf(
                          controller.storeSlug,
                          product.slug,
                        ),
                        parameters: {
                          'slug': controller.storeSlug,
                          'store': controller.storeId,
                          'name': controller.storeName,
                          'product': product.slug,
                          'currency': controller.currencyCode,
                        },
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
