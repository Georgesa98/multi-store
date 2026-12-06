import '../../../core/utils/json_read.dart';
import '../../cart/models/cart.dart';

class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.number,
    required this.store,
    required this.status,
    required this.paymentStatus,
    required this.subtotal,
    required this.deliveryFee,
    required this.discountTotal,
    required this.taxTotal,
    required this.total,
    required this.currency,
    required this.createdAt,
    required this.cancelReason,
  });

  final String id;
  final String number;
  final CartStoreBrief store;
  final String status;
  final String paymentStatus;
  final String subtotal;
  final String deliveryFee;
  final String discountTotal;
  final String taxTotal;
  final String total;
  final String currency;
  final String createdAt;
  final String cancelReason;

  factory OrderSummary.fromJson(Map<String, dynamic> json) {
    return OrderSummary(
      id: readString(json['id']),
      number: readString(json['number']),
      store: CartStoreBrief.fromJson(readMap(json['store'])),
      status: readString(json['status']),
      paymentStatus: readString(json['payment_status']),
      subtotal: readString(json['subtotal']),
      deliveryFee: readString(json['delivery_fee']),
      discountTotal: readString(json['discount_total']),
      taxTotal: readString(json['tax_total']),
      total: readString(json['total']),
      currency: readString(json['currency']),
      createdAt: readString(json['created_at']),
      cancelReason: readString(json['cancel_reason']),
    );
  }
}

class OrderItem {
  const OrderItem({
    required this.id,
    required this.name,
    required this.variantLabel,
    required this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
  });

  final String id;
  final String name;
  final String variantLabel;
  final String imageUrl;
  final String unitPrice;
  final int quantity;
  final String lineTotal;

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: readString(json['id']),
      name: readString(json['name_snapshot']),
      variantLabel: readString(json['variant_label_snapshot']),
      imageUrl: readString(json['image_url_snapshot']),
      unitPrice: readString(json['unit_price']),
      quantity: readInt(json['quantity']),
      lineTotal: readString(json['line_total']),
    );
  }
}

class OrderStatusEvent {
  const OrderStatusEvent({
    required this.id,
    required this.fromStatus,
    required this.toStatus,
    required this.actorRole,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String fromStatus;
  final String toStatus;
  final String actorRole;
  final String note;
  final String createdAt;

  factory OrderStatusEvent.fromJson(Map<String, dynamic> json) {
    return OrderStatusEvent(
      id: readString(json['id']),
      fromStatus: readString(json['from_status']),
      toStatus: readString(json['to_status']),
      actorRole: readString(json['actor_role']),
      note: readString(json['note']),
      createdAt: readString(json['created_at']),
    );
  }
}

class OrderDeliveryBrief {
  const OrderDeliveryBrief({
    required this.id,
    required this.status,
    required this.fee,
  });

  final String id;
  final String status;
  final String fee;

  factory OrderDeliveryBrief.fromJson(Map<String, dynamic> json) {
    return OrderDeliveryBrief(
      id: readString(json['id']),
      status: readString(json['status']),
      fee: readString(json['fee']),
    );
  }
}

class OrderDetail {
  const OrderDetail({
    required this.summary,
    required this.customerNote,
    required this.addressSnapshot,
    required this.items,
    required this.events,
    required this.delivery,
  });

  final OrderSummary summary;
  final String customerNote;
  final Map<String, dynamic> addressSnapshot;
  final List<OrderItem> items;
  final List<OrderStatusEvent> events;
  final OrderDeliveryBrief? delivery;

  String get id => summary.id;
  String get status => summary.status;

  String get addressText {
    final line1 = readString(addressSnapshot['line1']);
    final city = readString(addressSnapshot['city']);
    return [line1, city].where((s) => s.isNotEmpty).join('، ');
  }

  double? get deliveryLat {
    final raw = addressSnapshot['lat'];
    if (raw == null) return null;
    return double.tryParse(raw.toString());
  }

  double? get deliveryLng {
    final raw = addressSnapshot['lng'];
    if (raw == null) return null;
    return double.tryParse(raw.toString());
  }

  factory OrderDetail.fromJson(Map<String, dynamic> json) {
    final deliveryJson = json['delivery'];
    return OrderDetail(
      summary: OrderSummary.fromJson(json),
      customerNote: readString(json['customer_note']),
      addressSnapshot: readMap(json['address_snapshot']),
      items: readMapList(json['items']).map(OrderItem.fromJson).toList(),
      events: readMapList(json['events']).map(OrderStatusEvent.fromJson).toList(),
      delivery: deliveryJson is Map
          ? OrderDeliveryBrief.fromJson(Map<String, dynamic>.from(deliveryJson))
          : null,
    );
  }
}