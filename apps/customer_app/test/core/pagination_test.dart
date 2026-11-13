import 'package:customer_app/core/api/pagination.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PageResult', () {
    test('يقرأ صفحة offset ويعرف رقم الصفحة التالية', () {
      final page = PageResult<int>.fromJson(
        {
          'count': 42,
          'next': 'http://host/api/v1/stores/?page=3',
          'previous': 'http://host/api/v1/stores/?page=1',
          'results': [
            {'v': 1},
            {'v': 2},
          ],
        },
        (json) => json['v'] as int,
      );

      expect(page.count, 42);
      expect(page.results, [1, 2]);
      expect(page.hasMore, isTrue);
      expect(page.nextPage, 3);
      expect(page.nextCursor, isNull);
    });

    test('يقرأ صفحة cursor بلا count', () {
      final page = PageResult<int>.fromJson(
        {
          'next': 'http://host/api/v1/orders/?cursor=cD0y&page_size=10',
          'previous': null,
          'results': [
            {'v': 7},
          ],
        },
        (json) => json['v'] as int,
      );

      expect(page.count, isNull);
      expect(page.hasMore, isTrue);
      expect(page.nextCursor, 'cD0y');
      expect(page.nextPage, isNull);
    });

    test('الصفحة الأخيرة لا تعطي next', () {
      final page = PageResult<int>.fromJson(
        {'count': 0, 'next': null, 'previous': null, 'results': []},
        (json) => json['v'] as int,
      );

      expect(page.hasMore, isFalse);
      expect(page.results, isEmpty);
    });
  });
}
