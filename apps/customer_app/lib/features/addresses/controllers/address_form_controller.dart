import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../models/address.dart';
import '../repositories/address_repository.dart';

class AddressFormController extends GetxController {
  AddressFormController(this._repository, {this.existing});

  final AddressRepository _repository;
  final CustomerAddress? existing;

  final labelController = TextEditingController();
  final line1Controller = TextEditingController();
  final line2Controller = TextEditingController();
  final cityController = TextEditingController();
  final notesController = TextEditingController();
  final latController = TextEditingController();
  final lngController = TextEditingController();
  final isDefault = false.obs;
  final saving = false.obs;

  bool get isEditing => existing != null;

  @override
  void onInit() {
    super.onInit();
    final value = existing;
    if (value != null) {
      labelController.text = value.label;
      line1Controller.text = value.line1;
      line2Controller.text = value.line2;
      cityController.text = value.city;
      notesController.text = value.notes;
      latController.text = value.lat ?? '';
      lngController.text = value.lng ?? '';
      isDefault.value = value.isDefault;
    } else {
      cityController.text = 'دمشق';
    }
  }

  Map<String, dynamic> _body() {
    return {
      'label': labelController.text.trim(),
      'line1': line1Controller.text.trim(),
      'line2': line2Controller.text.trim(),
      'city': cityController.text.trim(),
      'notes': notesController.text.trim(),
      'lat': latController.text.trim(),
      'lng': lngController.text.trim(),
      'is_default': isDefault.value,
    };
  }

  Future<String?> save() async {
    if (line1Controller.text.trim().isEmpty) {
      return 'أدخل عنوان الشارع.';
    }
    if (cityController.text.trim().isEmpty) {
      return 'أدخل المدينة.';
    }
    if (latController.text.trim().isEmpty || lngController.text.trim().isEmpty) {
      return 'إحداثيات التوصيل (خط العرض والطول) مطلوبة.';
    }

    saving.value = true;
    try {
      final body = _body();
      if (isEditing) {
        await _repository.update(existing!.id, body);
      } else {
        await _repository.create(body);
      }
      return null;
    } catch (exception) {
      return describeApiError(exception);
    } finally {
      saving.value = false;
    }
  }

  @override
  void onClose() {
    labelController.dispose();
    line1Controller.dispose();
    line2Controller.dispose();
    cityController.dispose();
    notesController.dispose();
    latController.dispose();
    lngController.dispose();
    super.onClose();
  }
}