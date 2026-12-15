import type { AppRole, UserRole } from './types';

export const STORE_ROLES: readonly AppRole[] = ['store_admin', 'store_staff'];

export const PLATFORM_ROLES: readonly AppRole[] = ['super_admin'];

export function homePathForRole(role: UserRole | AppRole): string {
  if (PLATFORM_ROLES.includes(role as AppRole)) return '/platform';
  if (STORE_ROLES.includes(role as AppRole)) return '/dashboard';
  return '/forbidden';
}

export function isStoreRole(role: string): role is AppRole {
  return (STORE_ROLES as readonly string[]).includes(role);
}

export function isPlatformRole(role: string): role is AppRole {
  return (PLATFORM_ROLES as readonly string[]).includes(role);
}