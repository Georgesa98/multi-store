import { useQuery } from '@tanstack/react-query';
import { Link } from 'react-router-dom';

import { getPlatformOverview } from '@/api/platform-more';
import { StatCard } from '@/components/StatCard';
import { Card } from '@/components/ui/card';
import { formatMoney } from '@/lib/format';

const quickLinks = [
  { to: '/platform/stores', label: 'المتاجر' },
  { to: '/platform/orders', label: 'الطلبات' },
  { to: '/platform/payouts', label: 'المدفوعات' },
  { to: '/platform/users', label: 'المستخدمون' },
];

export function PlatformHomePage() {
  const query = useQuery({
    queryKey: ['platform', 'insights', 'overview'],
    queryFn: () => getPlatformOverview(),
  });
  const o = query.data;

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-2xl font-bold text-midnight">إدارة المنصة</h2>
        <p className="mt-1 text-slate">اعتماد المتاجر وإشراف المنصة.</p>
      </div>
      {o ? (
        <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
          <StatCard label="الطلبات" value={String(o.orders)} />
          <StatCard label="GMV" value={formatMoney(o.gmv, 'SYP')} />
          <StatCard label="متاجر نشطة" value={String(o.active_stores)} />
          <StatCard label="شركات نشطة" value={String(o.active_companies)} />
        </div>
      ) : null}
      <Card className="space-y-3">
        <p className="text-sm font-medium text-midnight">اختصارات</p>
        <div className="flex flex-wrap gap-3">
          {quickLinks.map((l) => (
            <Link key={l.to} to={l.to} className="text-sm font-semibold text-cyan-ink hover:underline">
              {l.label}
            </Link>
          ))}
        </div>
      </Card>
    </div>
  );
}