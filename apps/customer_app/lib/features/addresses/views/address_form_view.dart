import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/address_form_controller.dart';
import '../widgets/address_location_picker.dart';

class AddressFormView extends GetView<AddressFormController> {
  const AddressFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();

    return Scaffold(
      appBar: AppBar(
        title: Text(controller.isEditing ? 'تعديل العنوان' : 'عنوان جديد'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Form(
            key: formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: controller.labelController,
                  decoration: const InputDecoration(
                    labelText: 'التسمية (مثل: المنزل)',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller.line1Controller,
                  decoration: const InputDecoration(
                    labelText: 'الشارع والرقم *',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller.line2Controller,
                  decoration: const InputDecoration(
                    labelText: 'تفاصيل إضافية',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller.cityController,
                  decoration: const InputDecoration(labelText: 'المدينة *'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: controller.latController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'خط العرض *',
                          hintText: '33.510000',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: controller.lngController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'خط الطول *',
                          hintText: '36.290000',
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'مطلوب' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    final lat = double.tryParse(controller.latController.text);
                    final lng = double.tryParse(controller.lngController.text);
                    final initial = (lat != null && lng != null)
                        ? LatLng(lat, lng)
                        : null;
                    final picked = await AddressLocationPicker.show(
                      context,
                      initial: initial,
                    );
                    if (picked == null) return;
                    controller.latController.text =
                        picked.latitude.toStringAsFixed(6);
                    controller.lngController.text =
                        picked.longitude.toStringAsFixed(6);
                  },
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('اختر من الخريطة'),
                ),
                const SizedBox(height: 8),
                Text(
                  'الإحداثيات ضرورية لحساب رسوم التوصيل. مثال دمشق: 33.510000 و 36.290000',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: controller.notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'ملاحظة للمندوب',
                  ),
                ),
                const SizedBox(height: 8),
                Obx(
                  () => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('العنوان الافتراضي'),
                    value: controller.isDefault.value,
                    onChanged: (v) => controller.isDefault.value = v,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Obx(
            () => FilledButton(
              onPressed: controller.saving.value
                  ? null
                  : () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final message = await controller.save();
                      if (message != null) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(message)));
                        }
                        return;
                      }
                      Get.back(result: true);
                    },
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: controller.saving.value
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(controller.isEditing ? 'حفظ التعديلات' : 'حفظ العنوان'),
            ),
          ),
        ],
      ),
    );
  }
}