import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/api/error_messages.dart';
import '../models/notification.dart';
import '../controllers/notification_badge_controller.dart';
import '../repositories/notification_repository.dart';

class NotificationsController extends GetxController {
  NotificationsController(this._repository);

  final NotificationRepository _repository;

  final items = <AppNotification>[].obs;
  final isFirstLoad = true.obs;
  final isLoadingMore = false.obs;
  final hasMore = false.obs;
  final error = RxnString();
  final busy = false.obs;

  final scrollController = ScrollController();
  String? _cursor;

  int get unreadCount => items.where((n) => n.isUnread).length;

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
    if (refresh || items.isEmpty) isFirstLoad.value = true;
    isLoadingMore.value = false;
    _cursor = null;

    try {
      final page = await _repository.list();
      items.assignAll(page.results);
      _cursor = page.nextCursor;
      hasMore.value = page.hasMore;
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      isFirstLoad.value = false;
      _syncBadge();
    }
  }

  Future<void> loadMore() async {
    final cursor = _cursor;
    if (isFirstLoad.value || isLoadingMore.value || !hasMore.value || cursor == null) {
      return;
    }
    isLoadingMore.value = true;
    try {
      final page = await _repository.list(cursor: cursor);
      items.addAll(page.results);
      _cursor = page.nextCursor;
      hasMore.value = page.hasMore;
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> open(AppNotification item) async {
    if (item.isUnread) {
      await markRead(item);
    }
    final orderId = item.orderId;
    if (orderId != null) {
      await Get.toNamed(AppRoutes.orderDetailOf(orderId));
    }
  }

  Future<void> markRead(AppNotification item) async {
    if (!item.isUnread) return;
    busy.value = true;
    try {
      await _repository.markRead(item.id);
      final index = items.indexWhere((n) => n.id == item.id);
      if (index >= 0) {
        final old = items[index];
        items[index] = AppNotification(
          id: old.id,
          type: old.type,
          title: old.title,
          body: old.body,
          data: old.data,
          readAt: DateTime.now().toIso8601String(),
          createdAt: old.createdAt,
        );
      }
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      busy.value = false;
      _syncBadge();
    }
  }

  Future<void> markAllRead() async {
    busy.value = true;
    try {
      await _repository.markAllRead();
      await load(refresh: true);
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      busy.value = false;
      _syncBadge();
    }
  }

  void _syncBadge() {
    if (Get.isRegistered<NotificationBadgeController>()) {
      Get.find<NotificationBadgeController>().refresh();
    }
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      loadMore();
    }
  }
}