import { apiRequest } from './http';
import { clearTokens, loadRefreshToken, saveTokens } from './session';
import type { AuthResponse, User } from './types';

export async function login(email: string, password: string): Promise<AuthResponse> {
  const data = await apiRequest<AuthResponse>('/auth/login/', {
    method: 'POST',
    auth: false,
    body: { email, password },
  });
  saveTokens(data.access, data.refresh);
  return data;
}

export async function fetchMe(): Promise<User> {
  return apiRequest<User>('/auth/me/', { method: 'GET' });
}

export async function logout(): Promise<void> {
  const refresh = loadRefreshToken();
  try {
    if (refresh) {
      await apiRequest<void>('/auth/logout/', {
        method: 'POST',
        body: { refresh },
      });
    }
  } finally {
    clearTokens();
  }
}