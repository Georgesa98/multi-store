import { apiBaseUrl } from '@/lib/config';

export interface CursorPage<T> {
  results: T[];
  next: string | null;
  previous: string | null;
}

export interface OffsetPage<T> {
  count: number;
  next: string | null;
  previous: string | null;
  results: T[];
}

export function cursorFromNextUrl(url: string | null | undefined): string | null {
  if (!url) return null;
  try {
    const parsed = /^https?:\/\//i.test(url) ? new URL(url) : new URL(url, `${apiBaseUrl}/`);
    const value = parsed.searchParams.get('cursor');
    return value && value.length > 0 ? value : null;
  } catch {
    return null;
  }
}

export function pageFromNextUrl(url: string | null | undefined): number | null {
  if (!url) return null;
  try {
    const parsed = /^https?:\/\//i.test(url) ? new URL(url) : new URL(url, `${apiBaseUrl}/`);
    const raw = parsed.searchParams.get('page');
    if (!raw) return null;
    const page = Number.parseInt(raw, 10);
    return Number.isFinite(page) ? page : null;
  } catch {
    return null;
  }
}

export function buildQuery(params: Record<string, string | number | undefined>): string {
  const search = new URLSearchParams();
  for (const [key, value] of Object.entries(params)) {
    if (value === undefined || value === '') continue;
    search.set(key, String(value));
  }
  const qs = search.toString();
  return qs ? `?${qs}` : '';
}

/** Trailing slash before query string, per Django routes in `backend/schema.yml`. */
export function apiPath(path: string, qs = ''): string {
  const base = path.endsWith('/') ? path : `${path}/`;
  if (!qs) return base;
  const query = qs.startsWith('?') ? qs : `?${qs}`;
  return `${base}${query}`;
}