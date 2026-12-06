import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/widgets/app_error_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../controllers/addresses_controller.dart';
import '../models/address.dart';

class AddressesView extends GetView<AddressesController> {
  const AddressesView({super.key});

  Future<void> _openForm([CustomerAddress? existing]) async {
    final changed = await Get.toNamed(
      AppRoutes.addressForm,
      arguments: existing,
    );
    if (changed == true) await controller.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('عناويني'),
        actions: [
          IconButton(
            onPressed: _openForm,
            icon: const Icon(Icons.add),
            tooltip: 'عنوان جديد',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('عنوان جديد'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final error = controller.error.value;
        if (error != null && controller.addresses.isEmpty) {
          return AppErrorView(message: error, onRetry: controller.load);
        }

        if (controller.addresses.isEmpty) {
          return const EmptyState(
            icon: Icons.location_on_outlined,
            title: 'لا توجد عناوين',
            message: 'أضف عنوان التوصيل مع إحداثيات الموقع.',
          );
        }

        return RefreshIndicator(
          onRefresh: controller.load,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            itemCount: controller.addresses.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final address = controller.addresses[index];
              return _AddressCard(address: address, onEdit: () => _openForm(address));
            },
          ),
        );
      }),
    );
  }
}

class _AddressCard extends GetView<AddressesController> {
  const _AddressCard({required this.address, required this.onEdit});

  final CustomerAddress address;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    address.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                if (address.isDefault)
                  const Chip(
                    label: Text('افتراضي'),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text('${address.line1}، ${address.city}'),
            if (!address.hasCoordinates)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'بدون إحداثيات — لن يعمل التوصيل',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                TextButton(
                  onPressed: onEdit,
                  child: const Text('تعديل'),
                ),
                if (!address.isDefault)
                  TextButton(
                    onPressed: () => controller.makeDefault(address),
                    child: const Text('تعيين كافتراضي'),
                  ),
                const Spacer(),
                IconButton(
                  onPressed: () => _confirmDelete(context),
                  icon: Icon(
                    Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف العنوان'),
        content: const Text('هل تريد حذف هذا العنوان؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final message = await controller.deleteAddress(address);
      if (message != null && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }
  }
}