import '../../../core/utils/json_read.dart';

/// متجر مختصر داخل السلة (`StoreBrief`).
class CartStoreBrief {
  const CartStoreBrief({
    required this.id,
    required this.slug,
    required this.code,
    required this.name,
  });

  final String id;
  final String slug;
  final String code;
  final String name;

  String get initial => name.trim().isEmpty ? '؟' : name.trim().substring(0, 1);

  factory CartStoreBrief.fromJson(Map<String, dynamic> json) {
    return CartStoreBrief(
      id: readString(json['id']),
      slug: readString(json['slug']),
      code: readString(json['code']),
      name: readString(json['name']),
    );
  }
}

/// كوبون مطبّق على السلة، إن وُجد.
class CartCouponBrief {
  const CartCouponBrief({
    required this.id,
    required this.code,
    required this.discountType,
    required this.value,
  });

  final String id;
  final String code;
  final String discountType;
  final String value;

  factory CartCouponBrief.fromJson(Map<String, dynamic> json) {
    return CartCouponBrief(
      id: readString(json['id']),
      code: readString(json['code']),
      discountType: readString(json['discount_type']),
      value: readString(json['value']),
    );
  }
}

/// متغيّر داخل سطر السلة، مع بيانات المنتج للعرض.
class CartLineVariant {
  const CartLineVariant({
    required this.id,
    required this.sku,
    required this.label,
    required this.price,
    required this.compareAtPrice,
    required this.stockQty,
    required this.isActive,
    required this.productId,
    required this.productName,
    required this.productSlug,
    required this.image,
  });

  final String id;
  final String sku;
  final String label;
  final String price;
  final String? compareAtPrice;
  final int stockQty;
  final bool isActive;
  final String productId;
  final String productName;
  final String productSlug;
  final String image;

  String get displayLabel =>
      label.trim().isEmpty || label.trim().toLowerCase() == 'default'
          ? 'قياسي'
          : label.trim();

  bool get hasImage =>
      image.trim().isNotEmpty &&
      (image.startsWith('http://') ||
          image.startsWith('https://') ||
          image.startsWith('media/') ||
          image.startsWith('/media/'));

  String get initial => productName.trim().isEmpty
      ? '؟'
      : productName.trim().substring(0, 1);

  factory CartLineVariant.fromJson(Map<String, dynamic> json) {
    return CartLineVariant(
      id: readString(json['id']),
      sku: readString(json['sku']),
      label: readString(json['label']),
      price: readString(json['price']),
      compareAtPrice: readNullableString(json['compare_at_price']),
      stockQty: readInt(json['stock_qty']),
      isActive: readBool(json['is_active'], fallback: true),
      productId: readString(json['product']),
      productName: readString(json['product_name']),
      productSlug: readString(json['product_slug']),
      image: readNullableString(json['image']) ?? '',
    );
  }
}

/// سطر واحد في السلة.
class CartLine {
  const CartLine({
    required this.id,
    required this.variant,
    required this.quantity,
    required this.lineTotal,
  });

  final String id;
  final CartLineVariant variant;
  final int quantity;
  final String lineTotal;

  factory CartLine.fromJson(Map<String, dynamic> json) {
    final variantJson = json['variant'];
    return CartLine(
      id: readString(json['id']),
      variant: CartLineVariant.fromJson(
        variantJson is Map
            ? Map<String, dynamic>.from(variantJson)
            : const {},
      ),
      quantity: readInt(json['quantity']),
      lineTotal: readString(json['line_total']),
    );
  }
}

/// سلة متجر واحد.
class CustomerCart {
  const CustomerCart({
    required this.id,
    required this.store,
    required this.items,
    required this.coupon,
    required this.subtotal,
    required this.discountTotal,
    required this.total,
  });

  final String id;
  final CartStoreBrief store;
  final List<CartLine> items;
  final CartCouponBrief? coupon;
  final String subtotal;
  final String discountTotal;
  final String total;

  int get itemCount => items.fold(0, (sum, line) => sum + line.quantity);

  factory CustomerCart.fromJson(Map<String, dynamic> json) {
    final couponJson = json['coupon'];
    return CustomerCart(
      id: readString(json['id']),
      store: CartStoreBrief.fromJson(readMap(json['store'])),
      items: readMapList(json['items']).map(CartLine.fromJson).toList(),
      coupon: couponJson is Map
          ? CartCouponBrief.fromJson(Map<String, dynamic>.from(couponJson))
          : null,
      subtotal: readString(json['subtotal']),
      discountTotal: readString(json['discount_total']),
      total: readString(json['total']),
    );
  }
}