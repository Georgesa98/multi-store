import 'package:customer_app/features/checkout/models/checkout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CheckoutPreview', () {
    test('يجمع الإجمالي الكلي', () {
      final preview = CheckoutPreview.fromJson({
        'problems': [],
        'stores': [
          {
            'store': {
              'id': 's1',
              'slug': 'pizza',
              'code': 'PIZ',
              'name': 'بيتزا',
            },
            'cart_id': 'c1',
            'subtotal': '10000.00',
            'delivery_fee': '2000.00',
            'discount_total': '0.00',
            'tax_total': '0.00',
            'total': '12000.00',
            'currency': 'SYP',
            'problems': [],
          },
        ],
      });

      expect(preview.grandTotal, '12000.00');
      expect(preview.canCheckout, isTrue);
    });
  });
}