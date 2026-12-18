import type {
  DeliveryJobStatus,
  LedgerKind,
  OrderStatus,
  PayoutStatus,
  ProductStatus,
  StoreStatus,
} from '@/api/models';

export const orderStatusLabel: Record<OrderStatus, string> = {
  pending: 'بانتظار التأكيد',
  confirmed: 'مؤكّد',
  preparing: 'قيد التحضير',
  ready: 'جاهز',
  assigned: 'مسند للتوصيل',
  out_for_delivery: 'في الطريق',
  delivered: 'مُسلَّم',
  cancelled: 'ملغى',
  refunded: 'مسترد',
};

export const storeStatusLabel: Record<StoreStatus, string> = {
  pending: 'بانتظار الاعتماد',
  active: 'نشط',
  suspended: 'معلّق',
  closed: 'مغلق',
};

export const productStatusLabel: Record<ProductStatus, string> = {
  draft: 'مسودّة',
  active: 'نشط',
  archived: 'مؤرشف',
};

export const deliveryStatusLabel: Record<DeliveryJobStatus, string> = {
  unassigned: 'غير معيّن',
  requested: 'مطلوب',
  offered: 'معروض',
  accepted: 'مقبول',
  picked_up: 'تم الاستلام',
  delivered: 'مُسلَّم',
  failed: 'فشل',
  cancelled: 'ملغى',
};

export const payoutStatusLabel: Record<PayoutStatus, string> = {
  pending: 'معلّق',
  settled: 'مسوّى',
  paid: 'مدفوع',
};

export const ledgerKindLabel: Record<LedgerKind, string> = {
  sale: 'بيع',
  refund: 'استرداد',
  commission: 'عمولة',
  payout: 'دفعة',
};

export const userRoleLabel: Record<string, string> = {
  super_admin: 'سوبر أدمن',
  store_admin: 'مدير متجر',
  store_staff: 'فريق متجر',
  delivery_admin: 'مدير توصيل',
  delivery_staff: 'فريق توصيل',
  courier: 'ساعي',
  customer: 'زبون',
};

export const ORDER_STATUS_OPTIONS: { value: '' | OrderStatus; label: string }[] = [
  { value: '', label: 'كل الحالات' },
  { value: 'pending', label: orderStatusLabel.pending },
  { value: 'confirmed', label: orderStatusLabel.confirmed },
  { value: 'preparing', label: orderStatusLabel.preparing },
  { value: 'ready', label: orderStatusLabel.ready },
  { value: 'assigned', label: orderStatusLabel.assigned },
  { value: 'out_for_delivery', label: orderStatusLabel.out_for_delivery },
  { value: 'delivered', label: orderStatusLabel.delivered },
  { value: 'cancelled', label: orderStatusLabel.cancelled },
];

export const STORE_STATUS_OPTIONS: { value: '' | StoreStatus; label: string }[] = [
  { value: '', label: 'كل الحالات' },
  { value: 'pending', label: storeStatusLabel.pending },
  { value: 'active', label: storeStatusLabel.active },
  { value: 'suspended', label: storeStatusLabel.suspended },
  { value: 'closed', label: storeStatusLabel.closed },
];