export type OrderStatus =
  | 'pending'
  | 'confirmed'
  | 'preparing'
  | 'ready'
  | 'assigned'
  | 'out_for_delivery'
  | 'delivered'
  | 'cancelled'
  | 'refunded';

export type StoreStatus = 'pending' | 'active' | 'suspended' | 'closed';

export type ProductStatus = 'draft' | 'active' | 'archived';

export type DeliveryJobStatus =
  | 'unassigned'
  | 'requested'
  | 'offered'
  | 'accepted'
  | 'picked_up'
  | 'delivered'
  | 'failed'
  | 'cancelled';

export type PayoutStatus = 'pending' | 'settled' | 'paid';

export type LedgerKind = 'sale' | 'refund' | 'commission' | 'payout';

export type DiscountType = 'percent' | 'fixed';

export interface CustomerBrief {
  id: string;
  full_name: string;
  phone: string;
}

export interface StoreBrief {
  id: string;
  name: string;
  slug: string;
}

export interface OrderSummary {
  id: string;
  number: string;
  status: OrderStatus;
  store?: StoreBrief;
  customer: CustomerBrief;
  total: string;
  currency: string;
  payment_method: string;
  payment_status: string;
  created_at: string;
}

export interface OrderItem {
  id: string;
  name_snapshot: string;
  variant_label_snapshot: string;
  image_url_snapshot: string | null;
  quantity: number;
  unit_price: string;
  line_total: string;
}

export interface OrderStatusEvent {
  id: string;
  from_status: string;
  to_status: string;
  note: string;
  created_at: string;
}

export interface OrderDetail extends OrderSummary {
  subtotal: string;
  delivery_fee: string;
  discount_total: string;
  tax_total: string;
  customer_note: string;
  cancel_reason: string;
  address_snapshot: Record<string, unknown>;
  items: OrderItem[];
  events: OrderStatusEvent[];
}

export interface StorePlatform {
  id: string;
  slug: string;
  code: string;
  name: string;
  status: StoreStatus;
  currency: string;
  is_accepting_orders: boolean;
  owner_email: string;
  owner_full_name: string;
  suspended_reason?: string;
  created_at: string;
}

export interface DeliveryCompanyPlatform {
  id: string;
  slug: string;
  name: string;
  status: StoreStatus;
  is_accepting_jobs: boolean;
  owner_email: string;
  owner_full_name: string;
  suspended_reason?: string;
  created_at: string;
}

export interface OpeningHours {
  id: string;
  weekday: number;
  open_time: string;
  close_time: string;
  is_closed: boolean;
}

export interface OpeningHoursInput {
  weekday: number;
  open_time: string;
  close_time: string;
  is_closed: boolean;
}

export interface DeliveryCompanyBrief {
  id: string;
  slug: string;
  name: string;
  phone: string;
  status: StoreStatus;
}

export interface DeliveryPartner {
  id: string;
  company: DeliveryCompanyBrief;
  priority: number;
  is_active: boolean;
  created_at: string;
}

export interface StoreDashboard {
  id: string;
  slug: string;
  code: string;
  name: string;
  description: string;
  phone: string;
  address_text: string;
  status: StoreStatus;
  currency: string;
  commission_rate: string;
  is_accepting_orders: boolean;
  is_open: boolean;
  created_at: string;
}

export interface Category {
  id: string;
  parent: string | null;
  name: string;
  slug: string;
  sort_order: number;
  is_active: boolean;
}

export interface ProductVariant {
  id: string;
  sku: string;
  label: string;
  price: string;
  compare_at_price: string | null;
  stock_qty: number;
  is_active: boolean;
}

export interface ProductImage {
  id: string;
  image: string;
  alt: string;
  sort_order: number;
}

export interface ProductDashboard {
  id: string;
  category: string | null;
  category_name: string;
  name: string;
  slug: string;
  description: string;
  status: ProductStatus;
  is_available: boolean;
  avg_rating: string;
  rating_count: number;
  sold_count: number;
  images: ProductImage[];
  variants: ProductVariant[];
  created_at: string;
  updated_at: string;
}

export interface Coupon {
  id: string;
  code: string;
  discount_type: DiscountType;
  value: string;
  min_order_total: string;
  max_discount: string | null;
  starts_at: string | null;
  ends_at: string | null;
  max_uses: number | null;
  used_count: number;
  is_active: boolean;
}

export interface Review {
  id: string;
  order_item: string;
  rating: number;
  comment: string;
  store_reply: string;
  replied_at: string | null;
  customer_name: string;
  product_name: string;
  created_at: string;
}

export interface JobOrder {
  id: string;
  number: string;
  status: string;
}

export interface DeliveryJob {
  id: string;
  status: DeliveryJobStatus;
  fee: string;
  cash_to_collect: string;
  order: JobOrder;
  zone_name: string;
  created_at: string;
}

export interface InsightSummary {
  from_date: string;
  to_date: string;
  orders: number;
  orders_delivered: number;
  orders_cancelled: number;
  gross_sales: string;
  net_sales: string;
  delivery_fees: string;
  discounts: string;
  aov: string;
}

export interface OrdersByStatus {
  status: OrderStatus;
  count: number;
}

export interface TopProduct {
  product_id: string | null;
  name: string;
  qty_sold: number;
  revenue: string;
}

export interface LedgerEntry {
  id: string;
  kind: LedgerKind;
  gross: string;
  commission: string;
  net: string;
  order: string;
  created_at: string;
}

export interface PlatformOverview {
  from_date: string;
  to_date: string;
  orders: number;
  gmv: string;
  active_stores: number;
  active_companies: number;
}

export interface PlatformUser {
  id: string;
  email: string;
  full_name: string;
  phone: string;
  role: string;
  is_active: boolean;
  date_joined: string;
}

export interface Payout {
  id: string;
  store_name: string;
  company_name: string;
  period_start: string;
  period_end: string;
  cash_collected: string;
  store_net: string;
  company_net: string;
  status: PayoutStatus;
}