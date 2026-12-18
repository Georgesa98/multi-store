import 'package:customer_app/features/catalog/models/product.dart';
import 'package:customer_app/features/catalog/models/product_category.dart';
import 'package:customer_app/core/utils/money.dart';
import 'package:flutter_test/flutter_test.dart';

/// شكل الاستجابة الحقيقي من `GET /stores/pizza-place/products/`، منسوخاً كما
/// وصل: السعر نص، والحقول الرقمية نصية أيضاً، والصور `null` حتى يرفع المتجر.
Map<String, dynamic> _summaryJson({
  String price = '12000.00',
  Object? compareAt = '15000.00',
  bool inStock = true,
  bool isAvailable = true,
}) {
  return {
    'id': '10d4c8e4',
    'name': 'Margherita',
    'slug': 'margherita',
    'category_slug': 'pizza',
    'image': null,
    'price': price,
    'compare_at_price': compareAt,
    'in_stock': inStock,
    'avg_rating': '4.50',
    'rating_count': 12,
    'sold_count': 40,
    'is_available': isAvailable,
  };
}

void main() {
  group('ProductSummary', () {
    test('يفك السعر نصاً ويحفظ المقارنة', () {
      final product = ProductSummary.fromJson(_summaryJson());

      expect(product.price, '12000.00');
      expect(product.struckPrice, '15000.00');
      expect(product.avgRating, 4.5);
      expect(product.ratingCount, 12);
      expect(product.isOrderable, isTrue);
    });

    test('لا يشطب سعراً مساوياً أو أقل', () {
      expect(
        ProductSummary.fromJson(_summaryJson(compareAt: '12000.00')).struckPrice,
        isNull,
      );
      expect(
        ProductSummary.fromJson(_summaryJson(compareAt: '9000.00')).struckPrice,
        isNull,
      );
      expect(
        ProductSummary.fromJson(_summaryJson(compareAt: null)).struckPrice,
        isNull,
      );
    });

    test('نفدت الكمية يمنع الطلب حتى لو كان المنتج منشوراً', () {
      final product = ProductSummary.fromJson(_summaryJson(inStock: false));
      expect(product.isOrderable, isFalse);
    });

    test('منتج موقوف يمنع الطلب حتى مع وجود كمية', () {
      final product = ProductSummary.fromJson(_summaryJson(isAvailable: false));
      expect(product.isOrderable, isFalse);
    });

    test('صورة بالمسار النسبي تُعدّ صالحة للعرض', () {
      final relative = ProductSummary.fromJson({
        ..._summaryJson(),
        'image': 'media/catalog/products/a.png',
      });
      final absolute = ProductSummary.fromJson({
        ..._summaryJson(),
        'image': 'https://host/media/products/a.png',
      });

      expect(relative.hasImage, isTrue);
      expect(absolute.hasImage, isTrue);
    });

    test('حقول ناقصة لا ترمي استثناء', () {
      final product = ProductSummary.fromJson({'id': '1', 'name': 'x'});

      expect(product.price, isEmpty);
      expect(product.isOrderable, isFalse);
      expect(product.initial, 'x');
    });
  });

  group('ProductDetail', () {
    test('يفك الوصف والمتغيّرات والصور', () {
      final detail = ProductDetail.fromJson({
        ..._summaryJson(),
        'description': 'Fresh margherita.',
        'variants': [
          {
            'id': 'v1',
            'sku': 'PIZZA-PLACE-MARGHERITA-DEFAULT',
            'label': 'Default',
            'price': '12000.00',
            'compare_at_price': null,
            'stock_qty': 50,
            'is_active': true,
          },
        ],
        'images': [
          {'id': 'i1', 'url': 'https://host/media/p.jpg', 'alt': 'بيتزا'},
        ],
      });

      expect(detail.description, 'Fresh margherita.');
      expect(detail.variants.single.stockQty, 50);
      expect(detail.variants.single.inStock, isTrue);
      expect(detail.images.single.hasUrl, isTrue);
    });

    test('متغيّر «Default» يظهر باسم عربي مفهوم', () {
      final variant = ProductVariant.fromJson({
        'id': 'v1',
        'label': 'Default',
        'price': '1.00',
        'stock_qty': 0,
      });

      expect(variant.displayLabel, 'قياسي');
      expect(variant.inStock, isFalse);
    });

    test('متغيّر فارغ لا يرمي استثناء', () {
      final detail = ProductDetail.fromJson({'id': '1', 'name': 'x'});
      expect(detail.variants, isEmpty);
      expect(detail.images, isEmpty);
      expect(detail.description, isEmpty);
    });
  });

  group('ProductCategory', () {
    test('يفك القسم كما يرسله الخادم', () {
      final category = ProductCategory.fromJson({
        'id': '6b6c65f2',
        'parent': null,
        'name': 'Pizza',
        'slug': 'pizza',
        'sort_order': 1,
        'is_active': true,
      });

      expect(category.slug, 'pizza');
      expect(category.parent, isNull);
      expect(category.sortOrder, 1);
    });
  });

  group('currencyLabel', () {
    test('يحوّل رموز الخادم إلى ما يُكتب بعد المبلغ', () {
      expect(currencyLabel('SYP'), 'ل.س');
      expect(currencyLabel('syp'), 'ل.س');
      expect(currencyLabel('USD'), r'$');
      expect(currencyLabel(''), 'ل.س');
      expect(currencyLabel('EUR'), 'EUR');
    });
  });
}
