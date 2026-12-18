import { apiRequest } from './http';
import type {
  DeliveryCompanyPlatform,
  LedgerEntry,
  OrderSummary,
  Payout,
  PlatformOverview,
  PlatformUser,
} from './models';
import {
  apiPath,
  buildQuery,
  cursorFromNextUrl,
  pageFromNextUrl,
  type CursorPage,
  type OffsetPage,
} from './pagination';

export { cursorFromNextUrl, pageFromNextUrl };

export async function listPlatformCompanies(page = 1) {
  const qs = buildQuery({ page, page_size: 20 });
  return apiRequest<OffsetPage<DeliveryCompanyPlatform>>(apiPath('/platform/companies', qs));
}

export async function approveCompany(id: string) {
  return apiRequest<DeliveryCompanyPlatform>(`/platform/companies/${id}/approve/`, {
    method: 'POST',
    body: {},
  });
}

export async function suspendCompany(id: string, reason: string) {
  return apiRequest<DeliveryCompanyPlatform>(`/platform/companies/${id}/suspend/`, {
    method: 'POST',
    body: { reason },
  });
}

/** `suspended` → `active` (requires backend `POST .../reactivate/`). */
export async function reactivateCompany(id: string) {
  return apiRequest<DeliveryCompanyPlatform>(`/platform/companies/${id}/reactivate/`, {
    method: 'POST',
    body: {},
  });
}

export async function listPlatformUsers(page = 1, q?: string) {
  const qs = buildQuery({ page, page_size: 20, q });
  return apiRequest<OffsetPage<PlatformUser>>(apiPath('/platform/users', qs));
}

export async function patchPlatformUser(
  id: string,
  body: { is_active?: boolean; full_name?: string },
) {
  return apiRequest<PlatformUser>(`/platform/users/${id}/`, {
    method: 'PATCH',
    body,
  });
}

export async function listPlatformOrders(params: {
  cursor?: string;
  pageSize?: number;
  status?: string;
  q?: string;
} = {}) {
  const qs = buildQuery({
    cursor: params.cursor,
    page_size: params.pageSize ?? 20,
    status: params.status,
    q: params.q,
  });
  return apiRequest<CursorPage<OrderSummary>>(apiPath('/platform/orders', qs));
}

export async function getPlatformOverview(from?: string, to?: string) {
  const qs = buildQuery({ from, to });
  return apiRequest<PlatformOverview>(apiPath('/platform/insights/overview', qs));
}

export async function listPlatformLedger(page = 1) {
  const qs = buildQuery({ page, page_size: 20 });
  return apiRequest<OffsetPage<LedgerEntry>>(apiPath('/platform/ledger', qs));
}

export async function listPayouts(page = 1) {
  const qs = buildQuery({ page, page_size: 20 });
  return apiRequest<OffsetPage<Payout>>(apiPath('/platform/payouts', qs));
}

export async function settlePayout(id: string) {
  return apiRequest<Payout>(`/platform/payouts/${id}/settle/`, {
    method: 'POST',
    body: {},
  });
}

export async function markPayoutPaid(id: string) {
  return apiRequest<Payout>(`/platform/payouts/${id}/mark-paid/`, {
    method: 'POST',
    body: {},
  });
}