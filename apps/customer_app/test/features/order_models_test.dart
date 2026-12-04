import 'package:customer_app/features/orders/models/order.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OrderSummary', () {
    test('يفك ملخص الطلب', () {
      final order = OrderSummary.fromJson({
        'id': 'o1',
        'number': 'PIZ-0001',
        'store': {
          'id': 's1',
          'slug': 'pizza',
          'code': 'PIZ',
          'name': 'بيتزا',
        },
        'customer': {'id': 'u1', 'full_name': 'عميل'},
        'status': 'pending',
        'payment_status': 'unpaid',
        'subtotal': '10000.00',
        'delivery_fee': '2000.00',
        'discount_total': '0.00',
        'tax_total': '0.00',
        'total': '12000.00',
        'currency': 'SYP',
        'created_at': '2026-01-01T00:00:00Z',
        'delivered_at': null,
        'cancelled_at': null,
        'cancel_reason': '',
      });

      expect(order.number, 'PIZ-0001');
      expect(order.store.name, 'بيتزا');
    });
  });
}