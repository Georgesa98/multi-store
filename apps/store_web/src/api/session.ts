const ACCESS_KEY = 'ms_access';
const REFRESH_KEY = 'ms_refresh';

export function loadAccessToken(): string | null {
  return sessionStorage.getItem(ACCESS_KEY);
}

export function loadRefreshToken(): string | null {
  return sessionStorage.getItem(REFRESH_KEY);
}

export function saveTokens(access: string, refresh: string) {
  sessionStorage.setItem(ACCESS_KEY, access);
  sessionStorage.setItem(REFRESH_KEY, refresh);
}

export function clearTokens() {
  sessionStorage.removeItem(ACCESS_KEY);
  sessionStorage.removeItem(REFRESH_KEY);
}