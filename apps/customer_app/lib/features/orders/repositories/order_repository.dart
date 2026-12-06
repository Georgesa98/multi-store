import '../../../core/api/api_client.dart';
import '../../../core/api/pagination.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/utils/json_read.dart';
import '../models/order.dart';
import '../models/tracking_ticket.dart';

class OrderRepository {
  OrderRepository(this._api);

  final ApiClient _api;

  Future<PageResult<OrderSummary>> list({
    String? cursor,
    int pageSize = 20,
    String? status,
    String? storeId,
  }) {
    return _api.getPage<OrderSummary>(
      ApiConstants.ordersPath,
      query: {
        if (cursor != null) 'cursor': cursor,
        'page_size': pageSize,
        if (status != null && status.isNotEmpty) 'status': status,
        if (storeId != null && storeId.isNotEmpty) 'store': storeId,
      },
      parse: OrderSummary.fromJson,
    );
  }

  Future<OrderDetail> detail(String id) async {
    final data = await _api.get(ApiConstants.orderPath(id));
    return OrderDetail.fromJson(readMap(data));
  }

  Future<List<OrderStatusEvent>> timeline(String id) async {
    final data = await _api.get(ApiConstants.orderTimelinePath(id));
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => OrderStatusEvent.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<OrderDetail> cancel(String id, {String reason = ''}) async {
    final data = await _api.post(
      ApiConstants.orderCancelPath(id),
      data: {'reason': reason},
    );
    return OrderDetail.fromJson(readMap(data));
  }

  Future<TrackingTicket> trackingTicket(String orderId) async {
    final data = await _api.get(ApiConstants.orderWsTicketPath(orderId));
    return TrackingTicket.fromJson(readMap(data));
  }
}