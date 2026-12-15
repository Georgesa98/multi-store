import { apiRequest } from './http';
import type { StoreDashboard } from './models';

/** Fields writable on PATCH per `PatchedStoreDashboardRequest`. */
export type StoreDashboardPatch = Partial<
  Pick<
    StoreDashboard,
    'name' | 'description' | 'phone' | 'address_text' | 'is_accepting_orders'
  >
>;

export async function getStore() {
  return apiRequest<StoreDashboard>('/dashboard/store/', { method: 'GET' });
}

export async function patchStore(body: StoreDashboardPatch) {
  return apiRequest<StoreDashboard>('/dashboard/store/', {
    method: 'PATCH',
    body,
  });
}