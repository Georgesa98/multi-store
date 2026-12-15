import { useQuery } from '@tanstack/react-query';
import { useState } from 'react';

import { listDeliveries } from '@/api/dashboard-more';
import { pageFromNextUrl } from '@/api/pagination';
import { PaginationBar } from '@/components/PaginationBar';
import { QueryState } from '@/components/QueryState';
import { StatusBadge } from '@/components/StatusBadge';
import { Card } from '@/components/ui/card';
import { Select } from '@/components/ui/select';
import { deliveryStatusLabel } from '@/lib/labels';
import type { DeliveryJobStatus } from '@/api/models';
import { formatMoney } from '@/lib/format';

export function DeliveriesPage() {
  const [page, setPage] = useState(1);
  const [status, setStatus] = useState('');

  const query = useQuery({
    queryKey: ['dashboard', 'deliveries', page, status],
    queryFn: () => listDeliveries(page, status || undefined),
  });

  const rows = query.data?.results ?? [];

  return (
    <div className="space-y-5">
      <h2 className="text-2xl font-bold text-midnight">التوصيل</h2>
      <Select value={status} onChange={(e) => { setStatus(e.target.value); setPage(1); }} className="max-w-xs">
        <option value="">كل الحالات</option>
        {(Object.keys(deliveryStatusLabel) as DeliveryJobStatus[]).map((k) => (
          <option key={k} value={k}>
            {deliveryStatusLabel[k]}
          </option>
        ))}
      </Select>
      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={!rows.length} onRetry={() => void query.refetch()}>
        <div className="space-y-2">
          {rows.map((d) => (
            <Card key={d.id} className="flex flex-wrap items-center justify-between gap-3 p-4">
              <div>
                <p className="font-semibold text-midnight" dir="ltr">
                  طلب {d.order.number}
                </p>
                <p className="text-sm text-slate">{d.zone_name}</p>
              </div>
              <StatusBadge label={deliveryStatusLabel[d.status]} statusKey={d.status} />
              <p className="text-sm font-medium">{formatMoney(d.fee, 'SYP')}</p>
            </Card>
          ))}
        </div>
        <PaginationBar page={page} count={query.data?.count} hasPrevious={page > 1} hasNext={Boolean(pageFromNextUrl(query.data?.next ?? null))} onPage={setPage} />
      </QueryState>
    </div>
  );
}