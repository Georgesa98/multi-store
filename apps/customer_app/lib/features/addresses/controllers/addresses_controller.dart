import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../models/address.dart';
import '../repositories/address_repository.dart';

class AddressesController extends GetxController {
  AddressesController(this._repository);

  final AddressRepository _repository;

  final addresses = <CustomerAddress>[].obs;
  final isLoading = true.obs;
  final isSaving = false.obs;
  final error = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      final page = await _repository.list();
      addresses.assignAll(page.results);
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> deleteAddress(CustomerAddress address) async {
    isSaving.value = true;
    try {
      await _repository.delete(address.id);
      addresses.removeWhere((a) => a.id == address.id);
      return null;
    } catch (exception) {
      return describeApiError(exception);
    } finally {
      isSaving.value = false;
    }
  }

  Future<String?> makeDefault(CustomerAddress address) async {
    isSaving.value = true;
    try {
      final updated = await _repository.setDefault(address.id);
      for (var i = 0; i < addresses.length; i++) {
        addresses[i] = CustomerAddress(
          id: addresses[i].id,
          label: addresses[i].label,
          line1: addresses[i].line1,
          line2: addresses[i].line2,
          city: addresses[i].city,
          notes: addresses[i].notes,
          lat: addresses[i].lat,
          lng: addresses[i].lng,
          isDefault: addresses[i].id == updated.id,
        );
      }
      return null;
    } catch (exception) {
      return describeApiError(exception);
    } finally {
      isSaving.value = false;
    }
  }
}