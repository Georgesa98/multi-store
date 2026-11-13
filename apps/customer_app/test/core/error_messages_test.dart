import 'package:customer_app/core/api/api_exception.dart';
import 'package:customer_app/core/api/error_messages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('describeApiError', () {
    test('يشرح قفل الحساب مع المدة المتبقية', () {
      final message = describeApiError(
        ApiException(
          message: 'Too many failed attempts.',
          statusCode: 429,
          code: 'account_locked',
          retryAfter: const Duration(seconds: 30),
        ),
      );

      expect(message, contains('30'));
      expect(message, contains('الحساب'));
    });

    test('لا يعرض نص الخادم الإنجليزي عندما يكون الكود معروفاً', () {
      final message = describeApiError(
        ApiException(
          message: 'Not found.',
          statusCode: 404,
          code: 'not_found',
        ),
      );

      expect(message, 'العنصر المطلوب غير موجود.');
    });

    test('يعرض رسالة التحقق القادمة من الحقول', () {
      final message = describeApiError(
        ApiException(
          message: 'Enter a valid email address.',
          statusCode: 400,
          fieldErrors: const {
            'email': ['Enter a valid email address.'],
          },
        ),
      );

      expect(message, contains('valid email'));
    });

    test('يتعامل مع خطأ غير معروف بلا انفجار', () {
      expect(describeApiError(StateError('boom')), contains('غير متوقع'));
    });
  });
}
