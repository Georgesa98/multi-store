import 'package:customer_app/core/utils/delivery_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('orderCanLiveTrack', () {
    test('true when order is out_for_delivery', () {
      expect(
        orderCanLiveTrack(
          orderStatus: 'out_for_delivery',
          deliveryStatus: 'out_for_delivery',
          hasDelivery: true,
        ),
        isTrue,
      );
    });

    test('false when delivered', () {
      expect(
        orderCanLiveTrack(
          orderStatus: 'delivered',
          deliveryStatus: 'delivered',
          hasDelivery: true,
        ),
        isFalse,
      );
    });

    test('false without delivery', () {
      expect(
        orderCanLiveTrack(
          orderStatus: 'assigned',
          deliveryStatus: null,
          hasDelivery: false,
        ),
        isFalse,
      );
    });
  });

  test('deliveryStatusLabel translates known statuses', () {
    expect(deliveryStatusLabel('picked_up'), 'تم الاستلام من المتجر');
    expect(deliveryStatusLabel('unknown'), 'unknown');
  });
}