import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../controllers/stores_controller.dart';
import '../widgets/store_card.dart';

class StoresView extends GetView<StoresController> {
  const StoresView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('المتاجر'),
            Text(
              'اكتشف متاجرك المفضّلة',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.cyanInk,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: controller.searchController,
              onChanged: controller.onQueryChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'ابحث عن متجر أو صنف',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                filled: true,
                suffixIcon: Obx(
                  () => controller.query.value.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: 'مسح البحث',
                          icon: const Icon(Icons.close),
                          onPressed: controller.clearQuery,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: Obx(() {
        final error = controller.error.value;

        if (error != null && controller.stores.isEmpty) {
          return AppErrorView(
            message: error,
            onRetry: () => controller.load(refresh: true),
          );
        }

        if (controller.isFirstLoad.value && controller.stores.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.stores.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => controller.load(refresh: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 80),
                EmptyState(
                  icon: Icons.storefront_outlined,
                  title: 'لا توجد متاجر',
                  message: 'جرّب كلمة بحث أخرى، أو اسحب للأسفل للتحديث.',
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => controller.load(refresh: true),
          child: ListView.separated(
            controller: controller.scrollController,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: controller.stores.length + (controller.hasMore.value ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index >= controller.stores.length) {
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

              final store = controller.stores[index];
              return StoreCard(
                store: store,
                onTap: () => Get.toNamed(
                  AppRoutes.storeDetailOf(store.slug),
                  parameters: {
                    'slug': store.slug,
                    'store': store.id,
                    'name': store.name,
                    'currency': store.currency,
                  },
                ),
              );
            },
          ),
        );
      }),
    );
  }
}
