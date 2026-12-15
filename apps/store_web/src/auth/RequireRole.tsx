import { Navigate, Outlet } from 'react-router-dom';

import { isPlatformRole, isStoreRole } from '@/api/roles';
import type { AppRole } from '@/api/types';
import { useAuth } from './AuthProvider';

type Guard = 'store' | 'platform';

const allowed: Record<Guard, (role: string) => boolean> = {
  store: isStoreRole,
  platform: isPlatformRole,
};

export function RequireAuth() {
  const { isAuthenticated, isBootstrapping } = useAuth();

  if (isBootstrapping) {
    return (
      <div className="flex min-h-screen items-center justify-center text-slate">
        جاري التحميل…
      </div>
    );
  }

  if (!isAuthenticated) {
    return <Navigate to="/login" replace />;
  }

  return <Outlet />;
}

export function RequireRole({ kind }: { kind: Guard }) {
  const { user, isBootstrapping } = useAuth();

  if (isBootstrapping || !user) {
    return (
      <div className="flex min-h-[40vh] items-center justify-center text-slate">
        جاري التحميل…
      </div>
    );
  }

  if (!allowed[kind](user.role)) {
    return <Navigate to="/forbidden" replace />;
  }

  return <Outlet />;
}

export function GuestOnly() {
  const { isAuthenticated, isBootstrapping, user } = useAuth();

  if (isBootstrapping) {
    return (
      <div className="flex min-h-screen items-center justify-center text-slate">
        جاري التحميل…
      </div>
    );
  }

  if (isAuthenticated && user) {
    if (isPlatformRole(user.role as AppRole)) {
      return <Navigate to="/platform" replace />;
    }
    if (isStoreRole(user.role as AppRole)) {
      return <Navigate to="/dashboard" replace />;
    }
    return <Navigate to="/forbidden" replace />;
  }

  return <Outlet />;
}