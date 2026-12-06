import 'package:customer_app/features/stores/models/delivery_quote.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DeliveryQuote يفك رسوم التوصيل من الخادم', () {
    final quote = DeliveryQuote.fromJson({
      'company_id': 'c1',
      'company_name': 'FastCo',
      'zone_id': 'z1',
      'zone_name': 'Downtown',
      'fee': '5000.00',
      'min_order_total': '25000.00',
      'eta_minutes': 30,
      'currency': 'SYP',
    });

    expect(quote.fee, '5000.00');
    expect(quote.minOrderTotal, '25000.00');
    expect(quote.etaMinutes, 30);
    expect(quote.companyName, 'FastCo');
  });
}