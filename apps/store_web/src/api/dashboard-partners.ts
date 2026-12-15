import { apiRequest } from './http';
import type { DeliveryCompanyBrief, DeliveryPartner, OpeningHours, OpeningHoursInput } from './models';
import { apiPath, buildQuery, type OffsetPage } from './pagination';

export async function getOpeningHours() {
  return apiRequest<OpeningHours[]>('/dashboard/opening-hours/', { method: 'GET' });
}

export async function replaceOpeningHours(hours: OpeningHoursInput[]) {
  return apiRequest<OpeningHours[]>('/dashboard/opening-hours/', {
    method: 'PATCH',
    body: { hours },
  });
}

export async function listContractableCompanies(page = 1) {
  const qs = buildQuery({ page, page_size: 50 });
  return apiRequest<OffsetPage<DeliveryCompanyBrief>>(apiPath('/dashboard/companies', qs));
}

export async function listPartners(page = 1) {
  const qs = buildQuery({ page, page_size: 50 });
  return apiRequest<OffsetPage<DeliveryPartner>>(apiPath('/dashboard/partners', qs));
}

export async function createPartner(body: { company_id: string; priority?: number }) {
  return apiRequest<DeliveryPartner>('/dashboard/partners/', { method: 'POST', body });
}

export async function patchPartner(id: string, body: { priority?: number; is_active?: boolean }) {
  return apiRequest<DeliveryPartner>(`/dashboard/partners/${id}/`, { method: 'PATCH', body });
}

/** Sets `is_active=false` on the contract. */
export async function deactivatePartner(id: string) {
  return apiRequest<void>(`/dashboard/partners/${id}/`, { method: 'DELETE' });
}