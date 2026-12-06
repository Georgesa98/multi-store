import 'package:customer_app/features/marketplace/models/marketplace_category.dart';
import 'package:customer_app/features/marketplace/models/marketplace_product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MarketplaceCategory', () {
    test('يفك أعداد المنتجات والمتاجر', () {
      final category = MarketplaceCategory.fromJson({
        'name': 'Pizza',
        'product_count': 12,
        'store_count': 3,
      });

      expect(category.name, 'Pizza');
      expect(category.productCount, 12);
      expect(category.storeCount, 3);
    });
  });

  group('MarketplaceProduct', () {
    test('يلف المنتج والمتجر المضيف', () {
      final item = MarketplaceProduct.fromJson({
        'id': 'a1',
        'name': 'Cola',
        'slug': 'cola',
        'category_slug': 'drinks',
        'image': null,
        'price': '5000.00',
        'compare_at_price': null,
        'in_stock': true,
        'avg_rating': '4.20',
        'rating_count': 5,
        'sold_count': 100,
        'is_available': true,
        'store': {
          'id': 's1',
          'slug': 'pizza-place',
          'name': 'Pizza Place',
          'logo': 'https://cdn.example/logo.png',
        },
      });

      expect(item.summary.slug, 'cola');
      expect(item.summary.isOrderable, isTrue);
      expect(item.store.slug, 'pizza-place');
      expect(item.store.hasLogo, isTrue);
    });
  });
}