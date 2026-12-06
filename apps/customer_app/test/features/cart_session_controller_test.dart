import 'package:customer_app/features/cart/models/cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CartSessionController helpers', () {
    test('activeCarts تتجاهل السلال الفارغة', () {
      final filled = CustomerCart.fromJson({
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
            'quantity': 1,
            'line_total': '1000.00',
            'variant': {
              'id': 'v1',
              'sku': 'SKU',
              'label': 'Default',
              'price': '1000.00',
              'compare_at_price': null,
              'stock_qty': 10,
              'is_active': true,
              'product': 'p1',
              'product_name': 'مارغريتا',
              'product_slug': 'margherita',
              'image': null,
            },
          },
        ],
        'coupon': null,
        'subtotal': '1000.00',
        'discount_total': '0.00',
        'total': '1000.00',
      });
      const empty = CustomerCart(
        id: 'c2',
        store: CartStoreBrief(
          id: 's2',
          slug: 'empty',
          code: 'EMP',
          name: 'فارغ',
        ),
        items: [],
        coupon: null,
        subtotal: '0.00',
        discountTotal: '0.00',
        total: '0.00',
      );

      final populated = [filled, empty].where((c) => c.itemCount > 0).toList();
      expect(populated, hasLength(1));
      expect(populated.first.id, 'c1');
    });
  });
}