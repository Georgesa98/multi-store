import { useQuery } from '@tanstack/react-query';

import { getPlatformOverview } from '@/api/platform-more';
import { QueryState } from '@/components/QueryState';
import { StatCard } from '@/components/StatCard';
import { formatMoney } from '@/lib/format';

export function PlatformInsightsPage() {
  const query = useQuery({
    queryKey: ['platform', 'insights', 'overview'],
    queryFn: () => getPlatformOverview(),
  });
  const o = query.data;

  return (
    <div className="space-y-5">
      <h2 className="text-2xl font-bold text-midnight">تقارير المنصة</h2>
      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={!o} onRetry={() => void query.refetch()}>
        {o ? (
          <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <StatCard label="الطلبات" value={String(o.orders)} />
            <StatCard label="GMV" value={formatMoney(o.gmv, 'SYP')} />
            <StatCard label="متاجر نشطة" value={String(o.active_stores)} />
            <StatCard label="شركات نشطة" value={String(o.active_companies)} />
          </div>
        ) : null}
        {o ? (
          <p className="text-sm text-slate">
            الفترة: {o.from_date} — {o.to_date}
          </p>
        ) : null}
      </QueryState>
    </div>
  );
}