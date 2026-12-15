import { useAuth } from '@/auth/AuthProvider';

export function useStoreAdmin() {
  const { user } = useAuth();
  return user?.role === 'store_admin';
}