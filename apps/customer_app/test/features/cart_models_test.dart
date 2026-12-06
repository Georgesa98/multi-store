import 'package:customer_app/features/cart/models/cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CustomerCart', () {
    test('يحسب عدد القطع من الأسطر', () {
      final cart = CustomerCart.fromJson({
        'id': 'c1',
        'store': {
          'id': 's1',
          'slug': 'pizza',
          'code': 'PIZ',
          'name': 'بيتزا',
        },
        'items': [
          {
            'id': 'i1',
            'quantity': 2,
            'line_total': '24000.00',
            'variant': {
              'id': 'v1',
              'sku': 'SKU',
              'label': 'Default',
              'price': '12000.00',
              'compare_at_price': null,
              'stock_qty': 10,
              'is_active': true,
              'product': 'p1',
              'product_name': 'مارغريتا',
              'product_slug': 'margherita',
              'image': null,
            },
          },
          {
            'id': 'i2',
            'quantity': 1,
            'line_total': '8000.00',
            'variant': {
              'id': 'v2',
              'sku': 'SKU2',
              'label': 'كبير',
              'price': '8000.00',
              'compare_at_price': null,
              'stock_qty': 3,
              'is_active': true,
              'product': 'p2',
              'product_name': 'كولا',
              'product_slug': 'cola',
              'image': 'https://host/x.png',
            },
          },
        ],
        'coupon': null,
        'subtotal': '32000.00',
        'discount_total': '0.00',
        'total': '32000.00',
      });

      expect(cart.itemCount, 3);
      expect(cart.store.slug, 'pizza');
      expect(cart.items.first.variant.displayLabel, 'قياسي');
      expect(cart.items.last.variant.hasImage, isTrue);
    });
  });
}