import 'package:customer_app/features/notifications/models/notification.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppNotification', () {
    test('parses order_id from data for deep link', () {
      final n = AppNotification.fromJson({
        'id': '11111111-1111-1111-1111-111111111111',
        'type': 'order_update',
        'title': 'Order placed',
        'body': 'Order 42 at Demo was received.',
        'data': {
          'order_id': '22222222-2222-2222-2222-222222222222',
          'order_number': '42',
          'status': 'pending',
        },
        'read_at': null,
        'created_at': '2026-01-01T00:00:00Z',
      });

      expect(n.orderId, '22222222-2222-2222-2222-222222222222');
      expect(n.displayBody, isNotEmpty);
    });
  });
}