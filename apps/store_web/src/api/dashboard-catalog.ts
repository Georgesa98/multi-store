import { apiUpload, apiRequest } from './http';
import type { Category, ProductDashboard, ProductVariant } from './models';
import { apiPath, buildQuery, type OffsetPage } from './pagination';

export async function listCategories() {
  const qs = buildQuery({ page_size: 100 });
  const data = await apiRequest<OffsetPage<Category>>(apiPath('/dashboard/categories', qs));
  return data.results ?? [];
}

export async function createCategory(body: {
  name: string;
  slug?: string;
  parent?: string | null;
  sort_order?: number;
  is_active?: boolean;
}) {
  return apiRequest<Category>('/dashboard/categories/', { method: 'POST', body });
}

export async function deleteCategory(id: string) {
  return apiRequest<void>(`/dashboard/categories/${id}/`, { method: 'DELETE' });
}

export async function listProducts(params: {
  page?: number;
  pageSize?: number;
  q?: string;
  status?: string;
  category?: string;
} = {}) {
  const qs = buildQuery({
    page: params.page ?? 1,
    page_size: params.pageSize ?? 20,
    q: params.q,
    status: params.status,
    category: params.category,
  });
  return apiRequest<OffsetPage<ProductDashboard>>(apiPath('/dashboard/products', qs));
}

export async function getProduct(id: string) {
  return apiRequest<ProductDashboard>(`/dashboard/products/${id}/`, { method: 'GET' });
}

export async function createProduct(body: {
  name: string;
  slug?: string;
  category?: string | null;
  description?: string;
  status?: string;
  is_available?: boolean;
  price?: string | null;
  stock_qty?: number;
}) {
  return apiRequest<ProductDashboard>('/dashboard/products/', { method: 'POST', body });
}

/** DELETE archives the product (`draft` / soft retire per API). */
export async function archiveProduct(id: string) {
  return apiRequest<void>(`/dashboard/products/${id}/`, { method: 'DELETE' });
}

/** @deprecated Use `archiveProduct` */
export const deleteProduct = archiveProduct;

export async function patchProduct(
  id: string,
  body: Partial<{
    name: string;
    description: string;
    status: string;
    is_available: boolean;
    category: string | null;
  }>,
) {
  return apiRequest<ProductDashboard>(`/dashboard/products/${id}/`, {
    method: 'PATCH',
    body,
  });
}

export async function uploadProductImage(productId: string, file: File, alt = '') {
  const form = new FormData();
  form.append('image', file);
  if (alt) form.append('alt', alt);
  return apiUpload(`/dashboard/products/${productId}/images/`, form);
}

export async function createVariant(
  productId: string,
  body: { label: string; price: string; compare_at_price?: string | null },
) {
  return apiRequest<ProductVariant>(`/dashboard/products/${productId}/variants/`, {
    method: 'POST',
    body,
  });
}

export async function patchVariant(
  id: string,
  body: Partial<{ label: string; price: string; is_active: boolean }>,
) {
  return apiRequest<ProductVariant>(`/dashboard/variants/${id}/`, {
    method: 'PATCH',
    body,
  });
}

export type StockAdjustReason = 'restock' | 'sale' | 'cancel_return' | 'manual' | 'damage';

export async function adjustStock(
  variantId: string,
  body: { delta: number; reason: StockAdjustReason; note?: string },
) {
  return apiRequest(`/dashboard/variants/${variantId}/stock/`, {
    method: 'POST',
    body,
  });
}