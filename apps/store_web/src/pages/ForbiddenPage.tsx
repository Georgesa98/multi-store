import { Link } from 'react-router-dom';

import { Card } from '@/components/ui/card';

export function ForbiddenPage() {
  return (
    <div className="flex min-h-screen items-center justify-center bg-mist px-4">
      <Card className="max-w-md text-center">
        <h1 className="text-xl font-bold text-midnight">لا يوجد وصول</h1>
        <p className="mt-2 text-sm text-slate">
          هذا الحساب لا يملك صلاحية لوحة المتجر أو إدارة المنصة.
        </p>
        <Link
          to="/login"
          className="mt-6 inline-flex w-full items-center justify-center rounded-xl bg-midnight px-4 py-2.5 text-sm font-semibold text-white hover:bg-midnight/90"
        >
          العودة لتسجيل الدخول
        </Link>
      </Card>
    </div>
  );
}