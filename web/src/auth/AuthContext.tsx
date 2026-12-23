import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from 'react';
import { useQueryClient } from '@tanstack/react-query';
import { authApi } from '../api/endpoints';
import { setUnauthorizedHandler, tokenStore } from '../api/client';
import type { RegisterRequest, User } from '../api/types';

const USER_KEY = 'wens.user';
interface AuthState {
  user: User | null;
  login: (email: string, password: string) => Promise<User>;
  register: (r: RegisterRequest) => Promise<User>;
  logout: () => void;
}
const Ctx = createContext<AuthState | null>(null);

function readUser(): User | null {
  try { return tokenStore.get() ? (JSON.parse(localStorage.getItem(USER_KEY) ?? 'null') as User | null) : null; }
  catch { return null; }
}

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(readUser);
  const qc = useQueryClient();

  const logout = useCallback(() => {
    tokenStore.clear(); localStorage.removeItem(USER_KEY); setUser(null); qc.clear();
  }, [qc]);
  useEffect(() => setUnauthorizedHandler(logout), [logout]);

  const accept = useCallback((r: { token: string; user: User }) => {
    tokenStore.set(r.token); localStorage.setItem(USER_KEY, JSON.stringify(r.user)); setUser(r.user); return r.user;
  }, []);

  const value = useMemo<AuthState>(() => ({
    user, logout,
    login: async (e, p) => accept(await authApi.login(e, p)),
    register: async r => accept(await authApi.register(r)),
  }), [user, logout, accept]);
  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useAuth() {
  const v = useContext(Ctx);
  if (!v) throw new Error('AuthProvider missing');
  return v;
}
