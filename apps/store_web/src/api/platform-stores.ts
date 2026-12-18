import { apiRequest } from './http';
import type { StorePlatform } from './models';
import { apiPath, buildQuery, type OffsetPage } from './pagination';

export async function listPlatformStores(params: {
  page?: number;
  pageSize?: number;
} = {}): Promise<OffsetPage<StorePlatform>> {
  const qs = buildQuery({
    page: params.page ?? 1,
    page_size: params.pageSize ?? 20,
  });
  const data = await apiRequest<OffsetPage<StorePlatform>>(apiPath('/platform/stores', qs));
  return {
    count: data.count ?? 0,
    results: data.results ?? [],
    next: data.next ?? null,
    previous: data.previous ?? null,
  };
}

export async function approveStore(id: string) {
  return apiRequest<StorePlatform>(`/platform/stores/${id}/approve/`, {
    method: 'POST',
    body: {},
  });
}

export async function suspendStore(id: string, reason: string) {
  return apiRequest<StorePlatform>(`/platform/stores/${id}/suspend/`, {
    method: 'POST',
    body: { reason },
  });
}

/** `suspended` → `active` (requires backend `POST .../reactivate/`). */
export async function reactivateStore(id: string) {
  return apiRequest<StorePlatform>(`/platform/stores/${id}/reactivate/`, {
    method: 'POST',
    body: {},
  });
}

export async function createPlatformStore(body: {
  name: string;
  owner_email: string;
  owner_full_name: string;
  slug?: string;
  code?: string;
  description?: string;
  phone?: string;
  address_text?: string;
  lat?: string | null;
  lng?: string | null;
  owner_phone?: string;
  commission_rate?: string;
}) {
  return apiRequest<StorePlatform>('/platform/stores/', { method: 'POST', body });
}