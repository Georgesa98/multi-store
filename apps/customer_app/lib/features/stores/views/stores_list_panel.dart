import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../controllers/stores_controller.dart';
import '../widgets/store_card.dart';

/// قائمة المتاجر — جسم تبويب «متاجر».
class StoresListPanel extends GetView<StoresController> {
  const StoresListPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Obx(
            () => FilterChip(
              label: const Text('بالقرب مني (15 كم)'),
              selected: controller.nearbyOnly.value,
              onSelected: (enabled) async {
                final message = await controller.toggleNearby(enabled);
                if (message != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(message)),
                  );
                }
              },
            ),
          ),
        ),
        Expanded(child: _buildBody(context)),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    return Obx(() {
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
    });
  }
}