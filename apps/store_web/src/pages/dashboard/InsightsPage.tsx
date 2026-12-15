import { useQuery } from '@tanstack/react-query';

import { getInsightSummary, getOrdersByStatus, getTopProducts } from '@/api/dashboard-more';
import { QueryState } from '@/components/QueryState';
import { StatCard } from '@/components/StatCard';
import { Card } from '@/components/ui/card';
import { formatMoney } from '@/lib/format';
import { orderStatusLabel } from '@/lib/labels';
import type { OrderStatus } from '@/api/models';

export function InsightsPage() {
  const summary = useQuery({ queryKey: ['dashboard', 'insights', 'summary'], queryFn: () => getInsightSummary() });
  const byStatus = useQuery({ queryKey: ['dashboard', 'insights', 'status'], queryFn: () => getOrdersByStatus() });
  const top = useQuery({ queryKey: ['dashboard', 'insights', 'top'], queryFn: () => getTopProducts() });

  const s = summary.data;

  return (
    <div className="space-y-5">
      <h2 className="text-2xl font-bold text-midnight">التقارير</h2>
      <QueryState loading={summary.isLoading} error={summary.error as Error | null} isEmpty={!s} onRetry={() => void summary.refetch()}>
        {s ? (
          <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <StatCard label="الطلبات" value={String(s.orders)} />
            <StatCard label="صافي المبيعات" value={formatMoney(s.net_sales, 'SYP')} />
            <StatCard label="متوسط الطلب" value={formatMoney(s.aov, 'SYP')} />
            <StatCard label="مُسلَّمة" value={String(s.orders_delivered)} />
          </div>
        ) : null}
      </QueryState>
      <div className="grid gap-4 lg:grid-cols-2">
        <Card>
          <h3 className="font-semibold text-midnight">حسب الحالة</h3>
          <ul className="mt-3 space-y-1 text-sm text-slate">
            {(byStatus.data ?? []).map((row) => (
              <li key={row.status} className="flex justify-between">
                <span>{orderStatusLabel[row.status as OrderStatus]}</span>
                <span>{row.count}</span>
              </li>
            ))}
          </ul>
        </Card>
        <Card>
          <h3 className="font-semibold text-midnight">أفضل المنتجات</h3>
          <ul className="mt-3 space-y-1 text-sm text-slate">
            {(top.data ?? []).slice(0, 8).map((p) => (
              <li key={p.name} className="flex justify-between gap-2">
                <span className="truncate">{p.name}</span>
                <span>{p.qty_sold}</span>
              </li>
            ))}
          </ul>
        </Card>
      </div>
    </div>
  );
}