import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type ReactNode,
} from 'react';
import { useQuery, useQueryClient } from '@tanstack/react-query';

import * as authApi from '@/api/auth';
import { loadAccessToken } from '@/api/session';
import type { User } from '@/api/types';

interface AuthContextValue {
  user: User | null;
  isBootstrapping: boolean;
  isAuthenticated: boolean;
  login: (email: string, password: string) => Promise<User>;
  logout: () => Promise<void>;
  refreshProfile: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | null>(null);

export function AuthProvider({ children }: { children: ReactNode }) {
  const queryClient = useQueryClient();
  const [hasToken, setHasToken] = useState(() => Boolean(loadAccessToken()));

  const meQuery = useQuery({
    queryKey: ['auth', 'me'],
    queryFn: authApi.fetchMe,
    enabled: hasToken,
    retry: false,
    staleTime: 60_000,
  });

  useEffect(() => {
    if (meQuery.isError) {
      setHasToken(false);
    }
  }, [meQuery.isError]);

  const login = useCallback(
    async (email: string, password: string) => {
      const data = await authApi.login(email, password);
      setHasToken(true);
      queryClient.setQueryData(['auth', 'me'], data.user);
      return data.user;
    },
    [queryClient],
  );

  const logout = useCallback(async () => {
    await authApi.logout();
    setHasToken(false);
    queryClient.removeQueries({ queryKey: ['auth'] });
  }, [queryClient]);

  const refreshProfile = useCallback(async () => {
    await queryClient.invalidateQueries({ queryKey: ['auth', 'me'] });
  }, [queryClient]);

  const value = useMemo<AuthContextValue>(
    () => ({
      user: hasToken ? (meQuery.data ?? null) : null,
      isBootstrapping: hasToken && meQuery.isLoading,
      isAuthenticated: Boolean(hasToken && meQuery.data),
      login,
      logout,
      refreshProfile,
    }),
    [hasToken, meQuery.data, meQuery.isLoading, login, logout, refreshProfile],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}