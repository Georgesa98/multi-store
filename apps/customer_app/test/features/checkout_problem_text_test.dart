import 'package:customer_app/features/checkout/utils/checkout_problem_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CheckoutProblemText', () {
    test('يشرح الحد الأدنى للطلب بالعربية', () {
      final parsed = CheckoutProblemText.fromApi(
        'Minimum order for Downtown is 15000.00.',
        cartSubtotal: '9000.00',
      );
      expect(parsed.kind, CheckoutProblemKind.minOrder);
      expect(parsed.message, contains('15,000.00'));
      expect(parsed.message, contains('9,000.00'));
      expect(parsed.hint, isNotEmpty);
    });

    test('يترجم نقص الإحداثيات', () {
      final parsed = CheckoutProblemText.fromApi(
        'A delivery address with coordinates is required.',
      );
      expect(parsed.kind, CheckoutProblemKind.missingCoordinates);
      expect(parsed.message, contains('إحداثيات'));
    });
  });
}