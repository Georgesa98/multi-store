import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/order_detail_controller.dart';
import '../models/order.dart';

class OrderItemReviewButton extends GetView<OrderDetailController> {
  const OrderItemReviewButton({super.key, required this.item});

  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    if (!controller.canReviewItems) return const SizedBox.shrink();

    return Obx(() {
      final reviewed = controller.reviewedItemIds.contains(item.id);
      if (reviewed) {
        return TextButton.icon(
          onPressed: null,
          icon: const Icon(Icons.check_circle_outline, size: 18),
          label: const Text('تم التقييم'),
        );
      }

      final busy = controller.submittingReviewFor.value == item.id;
      return TextButton.icon(
        onPressed: busy ? null : () => _openReviewDialog(context),
        icon: busy
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.rate_review_outlined, size: 18),
        label: Text(busy ? 'جارٍ الإرسال…' : 'قيّم المنتج'),
      );
    });
  }

  Future<void> _openReviewDialog(BuildContext context) async {
    var rating = 5;
    final commentController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text('تقييم ${item.name}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'التقييم',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      return IconButton(
                        onPressed: () => setState(() => rating = star),
                        icon: Icon(
                          star <= rating ? Icons.star : Icons.star_border,
                          color: const Color(0xFFF59E0B),
                        ),
                      );
                    }),
                  ),
                  TextField(
                    controller: commentController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'تعليق (اختياري)',
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('تراجع'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('إرسال التقييم'),
              ),
            ],
          );
        },
      ),
    );

    if (confirmed != true || !context.mounted) {
      commentController.dispose();
      return;
    }

    final message = await controller.submitReview(
      orderItemId: item.id,
      rating: rating,
      comment: commentController.text.trim(),
    );
    commentController.dispose();

    if (context.mounted && message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('شكراً — تم حفظ تقييمك.')),
      );
    }
  }
}