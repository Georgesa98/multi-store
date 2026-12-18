import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';

import { listPlatformUsers, patchPlatformUser } from '@/api/platform-more';
import { pageFromNextUrl } from '@/api/pagination';
import { PaginationBar } from '@/components/PaginationBar';
import { QueryState } from '@/components/QueryState';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { userRoleLabel } from '@/lib/labels';
import { formatDateTime } from '@/lib/format';

export function UsersPage() {
  const [page, setPage] = useState(1);
  const [q, setQ] = useState('');
  const [search, setSearch] = useState('');
  const qc = useQueryClient();

  const query = useQuery({
    queryKey: ['platform', 'users', page, search],
    queryFn: () => listPlatformUsers(page, search || undefined),
  });

  const toggle = useMutation({
    mutationFn: ({ id, is_active }: { id: string; is_active: boolean }) => patchPlatformUser(id, { is_active }),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['platform', 'users'] }),
  });

  const rows = query.data?.results ?? [];

  return (
    <div className="space-y-5">
      <h2 className="text-2xl font-bold text-midnight">المستخدمون</h2>
      <form
        className="flex gap-2"
        onSubmit={(e) => {
          e.preventDefault();
          setSearch(q);
          setPage(1);
        }}
      >
        <Input value={q} onChange={(e) => setQ(e.target.value)} placeholder="بحث بالبريد أو الاسم" className="max-w-md" />
        <Button type="submit">بحث</Button>
      </form>
      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={!rows.length} onRetry={() => void query.refetch()}>
        <table className="min-w-full overflow-hidden rounded-2xl border border-line bg-white text-sm shadow-sm">
          <thead className="bg-mist text-slate">
            <tr>
              <th className="px-4 py-3 text-start">المستخدم</th>
              <th className="px-4 py-3 text-start">الدور</th>
              <th className="px-4 py-3 text-start">الحالة</th>
              <th className="px-4 py-3 text-start">انضم</th>
              <th className="px-4 py-3 text-start" />
            </tr>
          </thead>
          <tbody className="divide-y divide-line">
            {rows.map((u) => (
              <tr key={u.id}>
                <td className="px-4 py-3">
                  <p className="font-medium text-midnight">{u.full_name || '—'}</p>
                  <p className="text-xs text-slate" dir="ltr">
                    {u.email}
                  </p>
                </td>
                <td className="px-4 py-3">{userRoleLabel[u.role] ?? u.role}</td>
                <td className="px-4 py-3">{u.is_active ? 'نشط' : 'معطّل'}</td>
                <td className="px-4 py-3 text-slate">{formatDateTime(u.date_joined)}</td>
                <td className="px-4 py-3">
                  <Button
                    type="button"
                    variant="secondary"
                    className="!text-xs"
                    disabled={toggle.isPending}
                    onClick={() => toggle.mutate({ id: u.id, is_active: !u.is_active })}
                  >
                    {u.is_active ? 'تعطيل' : 'تفعيل'}
                  </Button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        <PaginationBar page={page} count={query.data?.count} hasPrevious={page > 1} hasNext={Boolean(pageFromNextUrl(query.data?.next ?? null))} onPage={setPage} />
      </QueryState>
    </div>
  );
}