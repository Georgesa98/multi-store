import { apiUrl } from '@/lib/config';
import {
  clearTokens,
  loadAccessToken,
  loadRefreshToken,
  saveTokens,
} from './session';
import { ApiError, type ApiErrorBody, type TokenRefreshResponse } from './types';

type RequestOptions = Omit<RequestInit, 'body'> & {
  body?: unknown;
  auth?: boolean;
};

let refreshPromise: Promise<string | null> | null = null;

async function parseError(response: Response): Promise<ApiError> {
  let body: ApiErrorBody | null = null;
  try {
    body = (await response.json()) as ApiErrorBody;
  } catch {
    body = null;
  }
  const detail =
    (typeof body?.detail === 'string' && body.detail) ||
    (typeof body?.message === 'string' && body.message) ||
    response.statusText ||
    'خطأ في الطلب';
  return new ApiError(response.status, detail, body);
}

async function refreshAccessToken(): Promise<string | null> {
  const refresh = loadRefreshToken();
  if (!refresh) return null;

  const response = await fetch(apiUrl('/auth/refresh/'), {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
    body: JSON.stringify({ refresh }),
  });

  if (!response.ok) {
    clearTokens();
    return null;
  }

  const data = (await response.json()) as TokenRefreshResponse;
  saveTokens(data.access, data.refresh);
  return data.access;
}

async function getAuthHeader(): Promise<string | null> {
  const existing = loadAccessToken();
  if (existing) return `Bearer ${existing}`;
  return null;
}

export async function apiRequest<T>(
  path: string,
  options: RequestOptions = {},
): Promise<T> {
  const { body, auth = true, headers: initHeaders, ...rest } = options;

  const headers = new Headers(initHeaders);
  if (body !== undefined) {
    headers.set('Content-Type', 'application/json');
  }
  headers.set('Accept', 'application/json');

  if (auth) {
    const token = await getAuthHeader();
    if (token) headers.set('Authorization', token);
  }

  const execute = () =>
    fetch(apiUrl(path), {
      ...rest,
      headers,
      body: body === undefined ? undefined : JSON.stringify(body),
    });

  let response = await execute();

  if (auth && response.status === 401) {
    if (!refreshPromise) {
      refreshPromise = refreshAccessToken().finally(() => {
        refreshPromise = null;
      });
    }
    const newAccess = await refreshPromise;
    if (newAccess) {
      headers.set('Authorization', `Bearer ${newAccess}`);
      response = await execute();
    }
  }

  if (response.status === 204) {
    return undefined as T;
  }

  if (!response.ok) {
    throw await parseError(response);
  }

  return (await response.json()) as T;
}

/** Multipart upload (e.g. product images). */
export async function apiUpload<T>(path: string, formData: FormData): Promise<T> {
  const headers = new Headers();
  headers.set('Accept', 'application/json');

  const token = await getAuthHeader();
  if (token) headers.set('Authorization', token);

  const execute = () =>
    fetch(apiUrl(path), { method: 'POST', headers, body: formData });

  let response = await execute();

  if (response.status === 401) {
    if (!refreshPromise) {
      refreshPromise = refreshAccessToken().finally(() => {
        refreshPromise = null;
      });
    }
    const newAccess = await refreshPromise;
    if (newAccess) {
      headers.set('Authorization', `Bearer ${newAccess}`);
      response = await execute();
    }
  }

  if (!response.ok) {
    throw await parseError(response);
  }

  if (response.status === 204) {
    return undefined as T;
  }

  return (await response.json()) as T;
}