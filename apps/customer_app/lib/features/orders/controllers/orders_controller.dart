import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/api/error_messages.dart';
import '../models/order.dart';
import '../repositories/order_repository.dart';

class OrdersController extends GetxController {
  OrdersController(this._repository);

  final OrderRepository _repository;

  static const pageSize = 20;

  final orders = <OrderSummary>[].obs;
  final isFirstLoad = true.obs;
  final isLoadingMore = false.obs;
  final hasMore = false.obs;
  final error = RxnString();
  final statusFilter = ''.obs;

  final scrollController = ScrollController();
  String? _cursor;

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    load();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  Future<void> load({bool refresh = false}) async {
    error.value = null;
    if (refresh || orders.isEmpty) isFirstLoad.value = true;
    isLoadingMore.value = false;
    _cursor = null;

    try {
      final page = await _repository.list(
        pageSize: pageSize,
        status: statusFilter.value,
      );
      orders.assignAll(page.results);
      _cursor = page.nextCursor;
      hasMore.value = page.hasMore;
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      isFirstLoad.value = false;
    }
  }

  Future<void> loadMore() async {
    final cursor = _cursor;
    if (isFirstLoad.value || isLoadingMore.value || !hasMore.value || cursor == null) {
      return;
    }

    isLoadingMore.value = true;
    try {
      final page = await _repository.list(
        cursor: cursor,
        pageSize: pageSize,
        status: statusFilter.value,
      );
      orders.addAll(page.results);
      _cursor = page.nextCursor;
      hasMore.value = page.hasMore;
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      isLoadingMore.value = false;
    }
  }

  void selectStatus(String status) {
    if (statusFilter.value == status) return;
    statusFilter.value = status;
    load(refresh: true);
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      loadMore();
    }
  }
}