String deliveryStatusLabel(String status) {
  switch (status) {
    case 'requested':
      return 'طُلب مندوب';
    case 'offered':
      return 'عرض على مندوب';
    case 'accepted':
      return 'قبل المندوب';
    case 'picked_up':
      return 'تم الاستلام من المتجر';
    case 'out_for_delivery':
      return 'في الطريق';
    case 'delivered':
      return 'تم التسليم';
    case 'failed':
      return 'فشل التوصيل';
    case 'cancelled':
      return 'أُلغي';
    default:
      return status;
  }
}

bool isTrackableOrderStatus(String status) {
  return const {'assigned', 'out_for_delivery'}.contains(status);
}

bool orderCanLiveTrack({
  required String orderStatus,
  required String? deliveryStatus,
  required bool hasDelivery,
}) {
  if (!hasDelivery || deliveryStatus == null) return false;
  if (const {'delivered', 'cancelled', 'refunded'}.contains(orderStatus)) {
    return false;
  }
  if (const {'delivered', 'failed', 'cancelled'}.contains(deliveryStatus)) {
    return false;
  }
  return isTrackableOrderStatus(orderStatus) ||
      const {'accepted', 'picked_up', 'out_for_delivery'}.contains(
        deliveryStatus,
      );
}