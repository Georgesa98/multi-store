import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';

import { listPayouts, markPayoutPaid, settlePayout } from '@/api/platform-more';
import { pageFromNextUrl } from '@/api/pagination';
import { PaginationBar } from '@/components/PaginationBar';
import { QueryState } from '@/components/QueryState';
import { StatusBadge } from '@/components/StatusBadge';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { formatMoney } from '@/lib/format';
import { payoutStatusLabel } from '@/lib/labels';

export function PayoutsPage() {
  const [page, setPage] = useState(1);
  const qc = useQueryClient();
  const query = useQuery({
    queryKey: ['platform', 'payouts', page],
    queryFn: () => listPayouts(page),
  });

  const action = useMutation({
    mutationFn: (payload: { id: string; type: 'settle' | 'paid' }) =>
      payload.type === 'settle' ? settlePayout(payload.id) : markPayoutPaid(payload.id),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['platform', 'payouts'] }),
  });

  const rows = query.data?.results ?? [];

  return (
    <div className="space-y-5">
      <h2 className="text-2xl font-bold text-midnight">المدفوعات</h2>
      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={!rows.length} onRetry={() => void query.refetch()}>
        <div className="space-y-2">
          {rows.map((p) => (
            <Card key={p.id} className="flex flex-wrap items-center justify-between gap-3 p-4">
              <div>
                <p className="font-semibold text-midnight">{p.store_name}</p>
                <p className="text-xs text-slate">{p.company_name}</p>
                <p className="text-xs text-slate">
                  {p.period_start} — {p.period_end}
                </p>
              </div>
              <div className="text-sm">
                <p>صافي المتجر: {formatMoney(p.store_net, 'SYP')}</p>
                <p className="text-slate">صافي الشركة: {formatMoney(p.company_net, 'SYP')}</p>
              </div>
              <StatusBadge label={payoutStatusLabel[p.status]} statusKey={p.status} />
              <PayoutActions p={p} busy={action.isPending} onSettle={() => action.mutate({ id: p.id, type: 'settle' })} onPaid={() => action.mutate({ id: p.id, type: 'paid' })} />
            </Card>
          ))}
        </div>
        <PaginationBar page={page} count={query.data?.count} hasPrevious={page > 1} hasNext={Boolean(pageFromNextUrl(query.data?.next ?? null))} onPage={setPage} />
      </QueryState>
    </div>
  );
}

function PayoutActions({
  p,
  busy,
  onSettle,
  onPaid,
}: {
  p: { status: string };
  busy: boolean;
  onSettle: () => void;
  onPaid: () => void;
}) {
  if (p.status === 'pending') {
    return (
      <Button type="button" disabled={busy} onClick={onSettle}>
        تسوية
      </Button>
    );
  }
  if (p.status === 'settled') {
    return (
      <Button type="button" disabled={busy} onClick={onPaid}>
        تأكيد الدفع
      </Button>
    );
  }
  return null;
}