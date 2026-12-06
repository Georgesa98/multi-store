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

  /// يتحدّث عند اختيار موقع من الخريطة لعرض ملخّص في الواجهة.
  final locationLabel = RxnString();

  bool get isEditing => existing != null;

  bool get hasCoordinates =>
      latController.text.trim().isNotEmpty && lngController.text.trim().isNotEmpty;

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
      _refreshLocationLabel();
    } else {
      cityController.text = 'دمشق';
    }
  }

  void setCoordinates({required double lat, required double lng}) {
    latController.text = lat.toStringAsFixed(6);
    lngController.text = lng.toStringAsFixed(6);
    _refreshLocationLabel();
  }

  void _refreshLocationLabel() {
    if (!hasCoordinates) {
      locationLabel.value = null;
      return;
    }
    locationLabel.value =
        '${latController.text.trim()} ، ${lngController.text.trim()}';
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
    if (!hasCoordinates) {
      return 'حدّد موقع التوصيل من الخريطة قبل الحفظ.';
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