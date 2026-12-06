import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/error_messages.dart';
import '../../../core/utils/idempotency.dart';
import '../../addresses/models/address.dart';
import '../../addresses/repositories/address_repository.dart';
import '../../cart/controllers/cart_session_controller.dart';
import '../../shell/controllers/shell_controller.dart';
import '../models/checkout.dart';
import '../repositories/checkout_repository.dart';

class CheckoutController extends GetxController {
  CheckoutController(
    this._checkout,
    this._addresses,
    this._cart,
    this.storeIds,
  );

  final CheckoutRepository _checkout;
  final AddressRepository _addresses;
  final CartSessionController _cart;
  final List<String> storeIds;

  final addresses = <CustomerAddress>[].obs;
  final selectedAddressId = RxnString();
  final preview = Rxn<CheckoutPreview>();
  final notesController = TextEditingController();

  final loadingAddresses = true.obs;
  final loadingPreview = false.obs;
  final submitting = false.obs;
  final error = RxnString();

  String? _idempotencyKey;

  @override
  void onInit() {
    super.onInit();
    _loadAddresses();
  }

  @override
  void onClose() {
    notesController.dispose();
    super.onClose();
  }

  CustomerAddress? get selectedAddress {
    final id = selectedAddressId.value;
    if (id == null) return null;
    for (final address in addresses) {
      if (address.id == id) return address;
    }
    return null;
  }

  Future<void> _loadAddresses() async {
    loadingAddresses.value = true;
    error.value = null;
    try {
      final page = await _addresses.list();
      addresses.assignAll(page.results);
      CustomerAddress? pick;
      for (final address in addresses) {
        if (address.isDefault) {
          pick = address;
          break;
        }
      }
      pick ??= addresses.isNotEmpty ? addresses.first : null;
      if (pick != null) {
        selectedAddressId.value = pick.id;
        await loadPreview();
      }
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      loadingAddresses.value = false;
    }
  }

  Future<void> selectAddress(String id) async {
    selectedAddressId.value = id;
    await loadPreview();
  }

  Future<void> loadPreview() async {
    final addressId = selectedAddressId.value;
    if (addressId == null || storeIds.isEmpty) return;

    loadingPreview.value = true;
    error.value = null;
    try {
      preview.value = await _checkout.preview(
        addressId: addressId,
        storeIds: storeIds,
      );
    } catch (exception) {
      error.value = describeApiError(exception);
      preview.value = null;
    } finally {
      loadingPreview.value = false;
    }
  }

  Future<void> submit() async {
    final addressId = selectedAddressId.value;
    final currentPreview = preview.value;
    if (addressId == null) {
      error.value = 'اختر عنوان التوصيل.';
      return;
    }
    if (currentPreview == null || !currentPreview.canCheckout) {
      error.value = 'أصلح المشاكل المعروضة قبل تأكيد الطلب.';
      return;
    }

    _idempotencyKey ??= newIdempotencyKey();
    submitting.value = true;
    error.value = null;
    try {
      final group = await _checkout.checkout(
        addressId: addressId,
        storeIds: storeIds,
        idempotencyKey: _idempotencyKey!,
        notes: notesController.text.trim(),
      );
      await _cart.load();
      Get.offNamed(
        AppRoutes.checkoutSuccess,
        parameters: {
          'group': group.id,
          'orders': group.orderIds.length.toString(),
        },
      );
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      submitting.value = false;
    }
  }

  Future<void> goToAddresses() async {
    final changed = await Get.toNamed(AppRoutes.addresses);
    if (changed == true || changed == null) {
      await _loadAddresses();
    }
  }

  void goToOrders() {
    Get.find<ShellController>().select(2);
    Get.until((route) => route.settings.name == AppRoutes.shell);
  }
}