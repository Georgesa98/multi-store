import { useInfiniteQuery } from '@tanstack/react-query';
import { useMemo, useState } from 'react';
import type { OrderStatus } from '@/api/models';
import { cursorFromNextUrl, listPlatformOrders } from '@/api/platform-more';
import { QueryState } from '@/components/QueryState';
import { StatusBadge } from '@/components/StatusBadge';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Select } from '@/components/ui/select';
import { formatDateTime, formatMoney } from '@/lib/format';
import { ORDER_STATUS_OPTIONS, orderStatusLabel } from '@/lib/labels';

export function PlatformOrdersPage() {
  const [status, setStatus] = useState<'' | OrderStatus>('');
  const [q, setQ] = useState('');
  const [search, setSearch] = useState('');

  const query = useInfiniteQuery({
    queryKey: ['platform', 'orders', { status, q }],
    queryFn: ({ pageParam }) =>
      listPlatformOrders({
        cursor: pageParam as string | undefined,
        status: status || undefined,
        q: q || undefined,
      }),
    initialPageParam: undefined as string | undefined,
    getNextPageParam: (last) => cursorFromNextUrl(last.next) ?? undefined,
  });

  const orders = useMemo(() => query.data?.pages.flatMap((p) => p.results) ?? [], [query.data]);

  return (
    <div className="space-y-5">
      <h2 className="text-2xl font-bold text-midnight">طلبات المنصة</h2>
      <Card className="flex flex-col gap-3 p-4 lg:flex-row lg:items-end">
        <Input
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === 'Enter') setQ(search.trim());
          }}
          placeholder="رقم الطلب أو الزبون"
          className="flex-1"
        />
        <Select value={status} onChange={(e) => setStatus(e.target.value as '' | OrderStatus)} className="max-w-xs">
          {ORDER_STATUS_OPTIONS.map((o) => (
            <option key={o.value || 'all'} value={o.value}>
              {o.label}
            </option>
          ))}
        </Select>
        <Button type="button" onClick={() => setQ(search.trim())}>
          تطبيق
        </Button>
      </Card>
      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={!orders.length} onRetry={() => void query.refetch()}>
        <div className="overflow-hidden rounded-2xl border border-line bg-white shadow-sm">
          <table className="min-w-full text-sm">
            <thead className="bg-mist text-slate">
              <tr>
                <th className="px-4 py-3 text-start">الطلب</th>
                <th className="px-4 py-3 text-start">المتجر</th>
                <th className="px-4 py-3 text-start">الزبون</th>
                <th className="px-4 py-3 text-start">الحالة</th>
                <th className="px-4 py-3 text-start">المبلغ</th>
                <th className="px-4 py-3 text-start">التاريخ</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-line">
              {orders.map((o) => (
                <tr key={o.id}>
                  <td className="px-4 py-3 font-semibold" dir="ltr">
                    {o.number}
                  </td>
                  <td className="px-4 py-3">{o.store?.name ?? '—'}</td>
                  <td className="px-4 py-3">{o.customer.full_name}</td>
                  <td className="px-4 py-3">
                    <StatusBadge label={orderStatusLabel[o.status]} statusKey={o.status} />
                  </td>
                  <td className="px-4 py-3">{formatMoney(o.total, o.currency)}</td>
                  <td className="px-4 py-3 text-slate">{formatDateTime(o.created_at)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        {query.hasNextPage ? (
          <span className="flex justify-center">
            <Button type="button" variant="secondary" disabled={query.isFetchingNextPage} onClick={() => void query.fetchNextPage()}>
              {query.isFetchingNextPage ? 'جاري التحميل…' : 'المزيد'}
            </Button>
          </span>
        ) : null}
      </QueryState>
    </div>
  );
}