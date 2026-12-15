import { apiRequest } from './http';
import type {
  Coupon,
  DeliveryJob,
  InsightSummary,
  LedgerEntry,
  OrdersByStatus,
  Review,
  TopProduct,
} from './models';
import { apiPath, buildQuery, type OffsetPage } from './pagination';

export async function listCoupons(page = 1) {
  const qs = buildQuery({ page, page_size: 20 });
  return apiRequest<OffsetPage<Coupon>>(apiPath('/dashboard/coupons', qs));
}

export async function createCoupon(body: {
  code: string;
  discount_type: 'percent' | 'fixed';
  value: string;
  min_order_total?: string;
  is_active?: boolean;
}) {
  return apiRequest<Coupon>('/dashboard/coupons/', { method: 'POST', body });
}

/** DELETE deactivates the coupon (`is_active=false`). */
export async function deactivateCoupon(id: string) {
  return apiRequest<void>(`/dashboard/coupons/${id}/`, { method: 'DELETE' });
}

export async function listReviews(page = 1) {
  const qs = buildQuery({ page, page_size: 20 });
  return apiRequest<OffsetPage<Review>>(apiPath('/dashboard/reviews', qs));
}

export async function replyToReview(id: string, reply: string) {
  return apiRequest<Review>(`/dashboard/reviews/${id}/reply/`, {
    method: 'POST',
    body: { reply },
  });
}

export async function listDeliveries(page = 1, status?: string) {
  const qs = buildQuery({ page, page_size: 20, status });
  return apiRequest<OffsetPage<DeliveryJob>>(apiPath('/dashboard/deliveries', qs));
}

export async function getInsightSummary(from?: string, to?: string) {
  const qs = buildQuery({ from, to });
  return apiRequest<InsightSummary>(apiPath('/dashboard/insights/summary', qs));
}

export async function getOrdersByStatus(from?: string, to?: string) {
  const qs = buildQuery({ from, to });
  const data = await apiRequest<OrdersByStatus[] | { results: OrdersByStatus[] }>(
    apiPath('/dashboard/insights/orders-by-status', qs),
  );
  return Array.isArray(data) ? data : (data.results ?? []);
}

export async function getTopProducts(from?: string, to?: string) {
  const qs = buildQuery({ from, to });
  const data = await apiRequest<TopProduct[] | { results: TopProduct[] }>(
    apiPath('/dashboard/insights/top-products', qs),
  );
  return Array.isArray(data) ? data : (data.results ?? []);
}

export async function listLedger(page = 1) {
  const qs = buildQuery({ page, page_size: 20 });
  return apiRequest<OffsetPage<LedgerEntry>>(apiPath('/dashboard/ledger', qs));
}