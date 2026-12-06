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

    test('يترجم خطأ الحقل القادم من DRF بدل عرضه بالإنجليزية', () {
      final message = describeApiError(
        ApiException(
          message: 'Enter a valid email address.',
          statusCode: 400,
          fieldErrors: const {
            'email': ['Enter a valid email address.'],
          },
        ),
      );

      expect(message, 'شكل البريد الإلكتروني غير صحيح.');
      expect(message, isNot(contains('valid email')));
    });

    test('يشرح البريد المستخدم مسبقاً كما يرسله الخادم فعلاً', () {
      final message = describeApiError(
        ApiException(
          message: 'An account with this email already exists.',
          statusCode: 400,
          fieldErrors: const {
            'email': ['An account with this email already exists.'],
          },
        ),
      );

      expect(message, 'هذا البريد الإلكتروني مستخدم بحساب آخر.');
    });

    test('الحقل غير المعروف يقول أين المشكلة بلا نص إنجليزي', () {
      final message = describeApiError(
        ApiException(
          message: 'Something odd.',
          statusCode: 400,
          fieldErrors: const {
            'phone': ['Something odd.'],
          },
        ),
      );

      expect(message, 'رقم الهاتف: قيمة غير مقبولة.');
    });

    test('أخطاء عدة حقول تُعرض بأسطر منفصلة', () {
      final message = describeApiError(
        ApiException(
          message: 'Invalid input.',
          statusCode: 400,
          fieldErrors: const {
            'full_name': ['This field may not be blank.'],
            'password': ['This password is too common.'],
          },
        ),
      );

      expect(message.split('\n'), [
        'الاسم الكامل مطلوب.',
        'كلمة المرور شائعة جداً، اختر كلمة أقوى.',
      ]);
    });

    test('يتعامل مع خطأ غير معروف بلا انفجار', () {
      expect(describeApiError(StateError('boom')), contains('غير متوقع'));
    });
  });
}
