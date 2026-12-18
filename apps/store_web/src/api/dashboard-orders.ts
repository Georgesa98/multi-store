import { apiRequest } from './http';
import type { OrderDetail, OrderSummary } from './models';
import { apiPath, buildQuery, cursorFromNextUrl, type CursorPage } from './pagination';

export interface ListDashboardOrdersParams {
  cursor?: string;
  pageSize?: number;
  status?: string;
  q?: string;
  from?: string;
  to?: string;
}

export async function listDashboardOrders(
  params: ListDashboardOrdersParams = {},
): Promise<CursorPage<OrderSummary>> {
  const qs = buildQuery({
    cursor: params.cursor,
    page_size: params.pageSize ?? 20,
    status: params.status,
    q: params.q,
    from: params.from,
    to: params.to,
  });
  const data = await apiRequest<CursorPage<OrderSummary>>(apiPath('/dashboard/orders', qs));
  return {
    results: data.results ?? [],
    next: data.next ?? null,
    previous: data.previous ?? null,
  };
}

export { cursorFromNextUrl };

export async function confirmOrder(id: string) {
  return apiRequest(`/dashboard/orders/${id}/confirm/`, { method: 'POST', body: {} });
}

export async function preparingOrder(id: string) {
  return apiRequest(`/dashboard/orders/${id}/preparing/`, { method: 'POST', body: {} });
}

export async function readyOrder(id: string) {
  return apiRequest(`/dashboard/orders/${id}/ready/`, { method: 'POST', body: {} });
}

export async function cancelOrder(id: string, note = '') {
  return apiRequest(`/dashboard/orders/${id}/cancel/`, {
    method: 'POST',
    body: { note },
  });
}

export async function getDashboardOrder(id: string) {
  return apiRequest<OrderDetail>(`/dashboard/orders/${id}/`, { method: 'GET' });
}