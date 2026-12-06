/// ترجمة عربية لحالات الطلب وحالة الدفع.
library;

String orderStatusLabel(String status) {
  switch (status) {
    case 'pending':
      return 'بانتظار التأكيد';
    case 'confirmed':
      return 'مؤكّد';
    case 'preparing':
      return 'قيد التحضير';
    case 'ready':
      return 'جاهز';
    case 'assigned':
      return 'معيّن لمندوب';
    case 'out_for_delivery':
      return 'في الطريق';
    case 'delivered':
      return 'تم التسليم';
    case 'cancelled':
      return 'ملغى';
    case 'refunded':
      return 'مسترد';
    default:
      return status;
  }
}

String paymentStatusLabel(String status) {
  switch (status) {
    case 'unpaid':
      return 'غير مدفوع';
    case 'collected':
      return 'تم التحصيل';
    case 'waived':
      return 'معفى';
    default:
      return status;
  }
}

bool canCustomerCancelOrder(String status) =>
    status == 'pending' || status == 'confirmed';