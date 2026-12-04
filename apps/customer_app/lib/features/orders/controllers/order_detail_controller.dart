import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/api/error_messages.dart';
import '../../../core/utils/delivery_status.dart';
import '../../../core/utils/order_status.dart';
import '../../reviews/repositories/review_repository.dart';
import '../models/order.dart';
import '../repositories/order_repository.dart';

class OrderDetailController extends GetxController {
  OrderDetailController(
    this._repository,
    this._reviewRepository,
    this.orderId,
  );

  final OrderRepository _repository;
  final ReviewRepository _reviewRepository;
  final String orderId;

  final order = Rxn<OrderDetail>();
  final isLoading = true.obs;
  final isCancelling = false.obs;
  final error = RxnString();

  final trackingActive = false.obs;
  final trackingError = RxnString();
  final liveDeliveryStatus = RxnString();
  final courierLat = Rxn<double>();
  final courierLng = Rxn<double>();
  final etaMinutes = RxnInt();

  final reviewedItemIds = <String>{}.obs;
  final submittingReviewFor = RxnString();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  bool _trackingStarted = false;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    _stopTracking();
    super.onClose();
  }

  bool get canCancel {
    final current = order.value;
    if (current == null) return false;
    return canCustomerCancelOrder(current.status);
  }

  bool get canReviewItems {
    final current = order.value;
    if (current == null) return false;
    return current.status == 'delivered';
  }

  bool get canTrack {
    final current = order.value;
    if (current == null) return false;
    return orderCanLiveTrack(
      orderStatus: current.status,
      deliveryStatus: current.delivery?.status,
      hasDelivery: current.delivery != null,
    );
  }

  String get liveStatusLabel {
    final delivery = liveDeliveryStatus.value;
    if (delivery != null && delivery.isNotEmpty) {
      return deliveryStatusLabel(delivery);
    }
    final current = order.value;
    if (current == null) return '';
    return orderStatusLabel(current.status);
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      order.value = await _repository.detail(orderId);
      if (canTrack && !_trackingStarted) {
        _trackingStarted = true;
        await connectTracking();
      }
    } catch (exception) {
      error.value = describeApiError(exception);
    } finally {
      isLoading.value = false;
    }
  }

  Future<String?> submitReview({
    required String orderItemId,
    required int rating,
    String comment = '',
  }) async {
    if (!canReviewItems) return 'التقييم متاح فقط بعد التسليم.';
    submittingReviewFor.value = orderItemId;
    try {
      await _reviewRepository.create(
        orderItemId: orderItemId,
        rating: rating,
        comment: comment,
      );
      reviewedItemIds.add(orderItemId);
      reviewedItemIds.refresh();
      return null;
    } catch (exception) {
      return describeApiError(exception);
    } finally {
      submittingReviewFor.value = null;
    }
  }

  Future<String?> cancel({String reason = ''}) async {
    if (!canCancel) return 'لا يمكن إلغاء هذا الطلب.';
    isCancelling.value = true;
    try {
      order.value = await _repository.cancel(orderId, reason: reason);
      _stopTracking();
      return null;
    } catch (exception) {
      return describeApiError(exception);
    } finally {
      isCancelling.value = false;
    }
  }

  Future<void> connectTracking() async {
    if (!canTrack) return;
    await _stopTracking();
    trackingError.value = null;
    trackingActive.value = true;
    try {
      final ticket = await _repository.trackingTicket(orderId);
      final uri = Uri.parse(ticket.url);
      _channel = WebSocketChannel.connect(uri);
      _subscription = _channel!.stream.listen(
        _onSocketMessage,
        onError: (_) {
          trackingError.value = 'انقطع الاتصال بالتتبّع.';
          trackingActive.value = false;
        },
        onDone: () {
          trackingActive.value = false;
        },
        cancelOnError: true,
      );
    } catch (exception) {
      trackingActive.value = false;
      trackingError.value = describeApiError(exception);
    }
  }

  void _onSocketMessage(dynamic raw) {
    Map<String, dynamic>? payload;
    if (raw is String) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          payload = Map<String, dynamic>.from(decoded);
        }
      } catch (_) {
        return;
      }
    } else if (raw is Map) {
      payload = Map<String, dynamic>.from(raw);
    }
    if (payload == null) return;

    switch (payload['type']) {
      case 'location':
        final lat = payload['lat'];
        final lng = payload['lng'];
        if (lat is num) courierLat.value = lat.toDouble();
        if (lng is num) courierLng.value = lng.toDouble();
      case 'status':
        final status = payload['status'];
        if (status is String && status.isNotEmpty) {
          liveDeliveryStatus.value = status;
        }
      case 'eta':
        final minutes = payload['minutes'];
        if (minutes is int) {
          etaMinutes.value = minutes;
        } else if (minutes is num) {
          etaMinutes.value = minutes.round();
        }
    }
  }

  Future<void> _stopTracking() async {
    await _subscription?.cancel();
    _subscription = null;
    await _channel?.sink.close();
    _channel = null;
    trackingActive.value = false;
  }
}