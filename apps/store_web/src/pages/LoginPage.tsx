import { useState, type FormEvent } from 'react';
import { useNavigate } from 'react-router-dom';

import { homePathForRole } from '@/api/roles';
import { ApiError } from '@/api/types';
import { useAuth } from '@/auth/AuthProvider';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';

export function LoginPage() {
  const { login } = useAuth();
  const navigate = useNavigate();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState<string | null>(null);
  const [pending, setPending] = useState(false);

  async function onSubmit(event: FormEvent) {
    event.preventDefault();
    setError(null);
    setPending(true);
    try {
      const user = await login(email.trim(), password);
      navigate(homePathForRole(user.role), { replace: true });
    } catch (err) {
      setError(
        err instanceof ApiError
          ? err.message
          : 'تعذّر تسجيل الدخول. تحقّق من البيانات وحاول مجدداً.',
      );
    } finally {
      setPending(false);
    }
  }

  return (
    <div className="flex min-h-screen items-center justify-center bg-mist px-4">
      <Card className="w-full max-w-md">
        {motionHeader()}
        <form className="mt-6 space-y-4" onSubmit={(e) => void onSubmit(e)}>
          <label className="block space-y-1.5">
            <span className="text-sm font-medium text-midnight">البريد الإلكتروني</span>
            <Input
              type="email"
              autoComplete="email"
              dir="ltr"
              className="text-left"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              required
            />
          </label>
          <label className="block space-y-1.5">
            <span className="text-sm font-medium text-midnight">كلمة المرور</span>
            <Input
              type="password"
              autoComplete="current-password"
              dir="ltr"
              className="text-left"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              required
            />
          </label>
          {error ? (
            <p className="rounded-xl bg-red-50 px-3 py-2 text-sm text-red-800" role="alert">
              {error}
            </p>
          ) : null}
          <Button type="submit" className="w-full" disabled={pending}>
            {pending ? 'جاري الدخول…' : 'دخول'}
          </Button>
        </form>
        <p className="mt-4 text-center text-xs text-slate">
          حسابات المتجر والمنصة فقط — لا يدعم هذا الموقع أدوار الزبون أو التوصيل.
        </p>
      </Card>
    </div>
  );
}

function motionHeader() {
  return (
    <div>
      <div className="mb-3 h-1.5 w-12 rounded-full bg-cyan" />
      <h1 className="text-2xl font-bold text-midnight">تسجيل الدخول</h1>
      <p className="mt-1 text-sm text-slate">لوحة المتجر أو إدارة المنصة</p>
    </div>
  );
}