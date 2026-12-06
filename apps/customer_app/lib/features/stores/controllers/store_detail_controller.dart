import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../models/store_public.dart';
import '../repositories/store_repository.dart';

/// صفحة متجر واحد، تُفتح على `stores/:slug`.
class StoreDetailController extends GetxController {
  StoreDetailController(this._repository, this.slug);

  final StoreRepository _repository;
  final String slug;

  final detail = Rxn<StoreDetail>();
  final isLoading = true.obs;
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
      detail.value = await _repository.detail(slug);
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      isLoading.value = false;
    }
  }
}
