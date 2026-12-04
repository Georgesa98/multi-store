import '../../../core/utils/json_read.dart';
import '../../cart/models/cart.dart';

class CheckoutStoreQuote {
  const CheckoutStoreQuote({
    required this.store,
    required this.cartId,
    required this.subtotal,
    required this.deliveryFee,
    required this.discountTotal,
    required this.taxTotal,
    required this.total,
    required this.currency,
    required this.problems,
  });

  final CartStoreBrief store;
  final String cartId;
  final String subtotal;
  final String deliveryFee;
  final String discountTotal;
  final String taxTotal;
  final String total;
  final String currency;
  final List<String> problems;

  bool get canCheckout => problems.isEmpty;

  factory CheckoutStoreQuote.fromJson(Map<String, dynamic> json) {
    return CheckoutStoreQuote(
      store: CartStoreBrief.fromJson(readMap(json['store'])),
      cartId: readString(json['cart_id']),
      subtotal: readString(json['subtotal']),
      deliveryFee: readString(json['delivery_fee']),
      discountTotal: readString(json['discount_total']),
      taxTotal: readString(json['tax_total']),
      total: readString(json['total']),
      currency: readString(json['currency']),
      problems: _readStringList(json['problems']),
    );
  }
}

class CheckoutPreview {
  const CheckoutPreview({
    required this.stores,
    required this.problems,
  });

  final List<CheckoutStoreQuote> stores;
  final List<String> problems;

  String get grandTotal {
    var sum = 0.0;
    for (final row in stores) {
      sum += double.tryParse(row.total.trim()) ?? 0;
    }
    return sum.toStringAsFixed(2);
  }

  bool get canCheckout => problems.isEmpty && stores.every((s) => s.canCheckout);

  factory CheckoutPreview.fromJson(Map<String, dynamic> json) {
    return CheckoutPreview(
      stores: readMapList(json['stores'])
          .map(CheckoutStoreQuote.fromJson)
          .toList(),
      problems: _readStringList(json['problems']),
    );
  }
}

class CheckoutGroup {
  const CheckoutGroup({
    required this.id,
    required this.notes,
    required this.orderIds,
    required this.createdAt,
  });

  final String id;
  final String notes;
  final List<String> orderIds;
  final String createdAt;

  factory CheckoutGroup.fromJson(Map<String, dynamic> json) {
    final orders = json['orders'];
    final ids = <String>[];
    if (orders is List) {
      for (final item in orders) {
        if (item is Map) {
          ids.add(readString(item['id']));
        }
      }
    }
    return CheckoutGroup(
      id: readString(json['id']),
      notes: readString(json['notes']),
      orderIds: ids,
      createdAt: readString(json['created_at']),
    );
  }
}

List<String> _readStringList(Object? value) {
  if (value is! List) return const [];
  return value.map((e) => readString(e)).where((s) => s.isNotEmpty).toList();
}