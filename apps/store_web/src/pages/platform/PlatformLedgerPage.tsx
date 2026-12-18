import { useQuery } from '@tanstack/react-query';
import { useState } from 'react';

import { listPlatformLedger } from '@/api/platform-more';
import { pageFromNextUrl } from '@/api/pagination';
import { PaginationBar } from '@/components/PaginationBar';
import { QueryState } from '@/components/QueryState';
import { formatDateTime, formatMoney } from '@/lib/format';
import { ledgerKindLabel } from '@/lib/labels';

export function PlatformLedgerPage() {
  const [page, setPage] = useState(1);
  const query = useQuery({
    queryKey: ['platform', 'ledger', page],
    queryFn: () => listPlatformLedger(page),
  });
  const rows = query.data?.results ?? [];

  return (
    <div className="space-y-5">
      <h2 className="text-2xl font-bold text-midnight">دفتر المنصة</h2>
      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={!rows.length} onRetry={() => void query.refetch()}>
        <table className="min-w-full overflow-hidden rounded-2xl border border-line bg-white text-sm shadow-sm">
          <thead className="bg-mist text-slate">
            <tr>
              <th className="px-4 py-3 text-start">النوع</th>
              <th className="px-4 py-3 text-start">الإجمالي</th>
              <th className="px-4 py-3 text-start">الصافي</th>
              <th className="px-4 py-3 text-start">التاريخ</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-line">
            {rows.map((e) => (
              <tr key={e.id}>
                <td className="px-4 py-3">{ledgerKindLabel[e.kind]}</td>
                <td className="px-4 py-3">{formatMoney(e.gross, 'SYP')}</td>
                <td className="px-4 py-3 font-medium">{formatMoney(e.net, 'SYP')}</td>
                <td className="px-4 py-3 text-slate">{formatDateTime(e.created_at)}</td>
              </tr>
            ))}
          </tbody>
        </table>
        <PaginationBar page={page} count={query.data?.count} hasPrevious={page > 1} hasNext={Boolean(pageFromNextUrl(query.data?.next ?? null))} onPage={setPage} />
      </QueryState>
    </div>
  );
}