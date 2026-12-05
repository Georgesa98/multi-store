import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../shell/widgets/shell_scaffold.dart';
import '../controllers/store_reviews_controller.dart';
import '../widgets/public_review_tile.dart';

class StoreReviewsView extends GetView<StoreReviewsController> {
  const StoreReviewsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ShellScaffold(
      appBar: AppBar(
        title: Text('تقييمات ${controller.storeName}'),
      ),
      body: Obx(() {
        final error = controller.error.value;

        if (error != null && controller.reviews.isEmpty) {
          return AppErrorView(
            message: error,
            onRetry: () => controller.load(refresh: true),
          );
        }

        if (controller.isFirstLoad.value && controller.reviews.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.reviews.isEmpty) {
          return RefreshIndicator(
            onRefresh: () => controller.load(refresh: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 80),
                EmptyState(
                  icon: Icons.rate_review_outlined,
                  title: 'لا توجد تقييمات بعد',
                  message: 'ستظهر هنا آراء العملاء بعد تسليم الطلبات.',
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
                controller.reviews.length + (controller.hasMore.value ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index >= controller.reviews.length) {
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
              return PublicReviewTile(review: controller.reviews[index]);
            },
          ),
        );
      }),
    );
  }
}