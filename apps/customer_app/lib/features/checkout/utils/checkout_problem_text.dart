import '../../../core/utils/money.dart';

/// يحوّل رسائل `problems` الإنجليزية من الـ API إلى نص عربي واضح مع إرشاد.
class CheckoutProblemText {
  const CheckoutProblemText({
    required this.message,
    this.hint,
    this.kind = CheckoutProblemKind.other,
    this.shortfall,
  });

  final String message;
  final String? hint;
  final CheckoutProblemKind kind;

  /// مبلغ إضافي مطلوب للحد الأدنى، إن وُجد.
  final String? shortfall;

  static CheckoutProblemText fromApi(
    String raw, {
    String? cartSubtotal,
    String currencyLabel = 'ل.س',
  }) {
    final text = raw.trim();
    if (text.isEmpty) {
      return const CheckoutProblemText(message: '');
    }

    final minOrder = RegExp(
      r'^Minimum order for (.+) is ([\d.]+)\.$',
    ).firstMatch(text);
    if (minOrder != null) {
      final zone = minOrder.group(1)!;
      final minimum = minOrder.group(2)!;
      final sub = double.tryParse(cartSubtotal?.trim() ?? '');
      final minVal = double.tryParse(minimum);
      String? gap;
      if (sub != null && minVal != null && sub < minVal) {
        gap = (minVal - sub).toStringAsFixed(2);
      }
      final minFormatted = formatMoney(minimum, currency: currencyLabel);
      final subFormatted =
          sub != null ? formatMoney(sub.toStringAsFixed(2), currency: currencyLabel) : null;
      final buffer = StringBuffer(
        'الحدّ الأدنى للطلب في منطقة «$zone» هو $minFormatted.',
      );
      if (subFormatted != null) {
        buffer.write(' مجموع منتجاتك الآن $subFormatted.');
      }
      if (gap != null) {
        buffer.write(
          ' أضف منتجات بقيمة ${formatMoney(gap, currency: currencyLabel)} على الأقل.',
        );
      }
      return CheckoutProblemText(
        message: buffer.toString(),
        hint: 'ارجع إلى السلة وزِد الكمية أو أضف منتجات أخرى من نفس المتجر.',
        kind: CheckoutProblemKind.minOrder,
        shortfall: gap,
      );
    }

    if (text == 'A delivery address with coordinates is required.') {
      return const CheckoutProblemText(
        message: 'عنوان التوصيل يحتاج إحداثيات (خط العرض وخط الطول).',
        hint: 'من «عناويني» عدّل العنوان وأدخل الإحداثيات — مثال دمشق: 33.510000 و 36.290000.',
        kind: CheckoutProblemKind.missingCoordinates,
      );
    }

    if (text == 'No delivery company covers this address for this store.') {
      return const CheckoutProblemText(
        message: 'لا توجد شركة توصيل تغطّي هذا العنوان لهذا المتجر.',
        hint: 'جرّب عنواناً آخر داخل منطقة التغطية، أو غيّر الإحداثيات إن كانت خاطئة.',
        kind: CheckoutProblemKind.noCoverage,
      );
    }

    if (text == 'There is nothing to check out.') {
      return const CheckoutProblemText(
        message: 'لا توجد سلال للدفع.',
        hint: 'أضف منتجات إلى السلة أولاً.',
        kind: CheckoutProblemKind.emptyCart,
      );
    }

    return CheckoutProblemText(
      message: text,
      hint: 'راجع السلة أو العنوان ثم أعد محاولة الدفع.',
      kind: CheckoutProblemKind.other,
    );
  }
}

enum CheckoutProblemKind {
  minOrder,
  missingCoordinates,
  noCoverage,
  emptyCart,
  other,
}