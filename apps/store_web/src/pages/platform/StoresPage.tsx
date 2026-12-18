import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';

import type { StorePlatform, StoreStatus } from '@/api/models';
import {
  approveStore,
  listPlatformStores,
  reactivateStore,
  suspendStore,
} from '@/api/platform-stores';
import { pageFromNextUrl } from '@/api/pagination';
import { ApiError } from '@/api/types';
import { QueryState } from '@/components/QueryState';
import { StatusBadge } from '@/components/StatusBadge';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Select } from '@/components/ui/select';
import { formatDateTime } from '@/lib/format';
import { STORE_STATUS_OPTIONS, storeStatusLabel } from '@/lib/labels';

export function StoresPage() {
  const [page, setPage] = useState(1);
  const [statusFilter, setStatusFilter] = useState<'' | StoreStatus>('');
  const [suspendTarget, setSuspendTarget] = useState<StorePlatform | null>(null);
  const [suspendReason, setSuspendReason] = useState('');
  const queryClient = useQueryClient();

  const query = useQuery({
    queryKey: ['platform', 'stores', page],
    queryFn: () => listPlatformStores({ page }),
  });

  const stores = useMemo(() => {
    const rows = query.data?.results ?? [];
    if (!statusFilter) return rows;
    return rows.filter((s) => s.status === statusFilter);
  }, [query.data?.results, statusFilter]);

  const mutation = useMutation({
    mutationFn: async (
      action:
        | { type: 'approve'; id: string }
        | { type: 'suspend'; id: string; reason: string }
        | { type: 'reactivate'; id: string },
    ) => {
      if (action.type === 'approve') return approveStore(action.id);
      if (action.type === 'reactivate') return reactivateStore(action.id);
      return suspendStore(action.id, action.reason);
    },
    onSuccess: () => {
      setSuspendTarget(null);
      setSuspendReason('');
      void queryClient.invalidateQueries({ queryKey: ['platform', 'stores'] });
    },
  });

  const mutationError =
    mutation.error instanceof ApiError ? mutation.error.message : null;

  const prevPage = query.data?.previous ? page - 1 : null;
  const nextPage = pageFromNextUrl(query.data?.next ?? null);

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-end justify-between gap-3">
        {motionHeader()}
        <Link to="/platform/stores/new">
          <Button type="button">+ متجر جديد</Button>
        </Link>
      </div>

      <Card className="flex flex-col gap-3 p-4 sm:flex-row sm:items-end">
        <label className="flex flex-col gap-1.5 sm:w-56">
          <span className="text-sm font-medium text-midnight">فلتر الحالة</span>
          <Select
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value as '' | StoreStatus)}
          >
            {STORE_STATUS_OPTIONS.map((opt) => (
              <option key={opt.value || 'all'} value={opt.value}>
                {opt.label}
              </option>
            ))}
          </Select>
        </label>
        <p className="text-xs text-slate">الفلتر يطبّق على الصفحة المعروضة حالياً.</p>
      </Card>

      {mutationError ? (
        <p className="rounded-xl bg-red-50 px-3 py-2 text-sm text-red-800" role="alert">
          {mutationError}
        </p>
      ) : null}

      <QueryState
        loading={query.isLoading}
        error={query.error instanceof Error ? query.error : null}
        isEmpty={!query.isLoading && stores.length === 0}
        onRetry={() => void query.refetch()}
        emptyMessage="لا توجد متاجر في هذه الصفحة."
      >
        <div className="overflow-hidden rounded-2xl border border-line bg-white shadow-sm">
          <div className="overflow-x-auto">
            <table className="min-w-full text-sm">
              <thead className="bg-mist text-slate">
                <tr>
                  <th className="px-4 py-3 text-start font-semibold">المتجر</th>
                  <th className="px-4 py-3 text-start font-semibold">المالك</th>
                  <th className="px-4 py-3 text-start font-semibold">الحالة</th>
                  <th className="px-4 py-3 text-start font-semibold">تاريخ الإنشاء</th>
                  <th className="px-4 py-3 text-start font-semibold">إجراء</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-line">
                {stores.map((store) => (
                  <tr key={store.id} className="hover:bg-mist/60">
                    <td className="px-4 py-3">
                      <div className="font-semibold text-midnight">{store.name}</div>
                      <div className="text-xs text-slate" dir="ltr">
                        {store.slug} · {store.code}
                      </div>
                    </td>
                    <td className="px-4 py-3">
                      <div className="font-medium text-midnight">{store.owner_full_name}</div>
                      <div className="text-xs text-slate" dir="ltr">
                        {store.owner_email}
                      </div>
                    </td>
                    <td className="px-4 py-3">
                      <StatusBadge
                        label={storeStatusLabel[store.status]}
                        statusKey={store.status}
                      />
                    </td>
                    <td className="px-4 py-3 text-slate">
                      {formatDateTime(store.created_at)}
                    </td>
                    <td className="px-4 py-3">
                      <div className="flex flex-wrap gap-2">
                        {store.status === 'pending' ? (
                          <Button
                            type="button"
                            className="!px-3 !py-1.5 !text-xs"
                            disabled={mutation.isPending}
                            onClick={() => mutation.mutate({ type: 'approve', id: store.id })}
                          >
                            اعتماد
                          </Button>
                        ) : null}
                        {store.status === 'active' ? (
                          <Button
                            type="button"
                            variant="secondary"
                            className="!px-3 !py-1.5 !text-xs"
                            disabled={mutation.isPending}
                            onClick={() => setSuspendTarget(store)}
                          >
                            تعليق
                          </Button>
                        ) : null}
                        {store.status === 'suspended' ? (
                          <Button
                            type="button"
                            className="!px-3 !py-1.5 !text-xs"
                            disabled={mutation.isPending}
                            onClick={() => mutation.mutate({ type: 'reactivate', id: store.id })}
                          >
                            إلغاء التعليق
                          </Button>
                        ) : null}
                        {store.status !== 'pending' &&
                        store.status !== 'active' &&
                        store.status !== 'suspended' ? (
                          <span className="text-xs text-slate">—</span>
                        ) : null}
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {motionPagination({
          count: query.data?.count,
          page,
          prevPage,
          nextPage,
          onPage: setPage,
        })}
      </QueryState>

      {suspendTarget ? (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-midnight/40 p-4">
          <Card className="w-full max-w-md">
            <h3 className="text-lg font-bold text-midnight">تعليق المتجر</h3>
            <p className="mt-1 text-sm text-slate">{suspendTarget.name}</p>
            <label className="mt-4 block space-y-1.5">
              <span className="text-sm font-medium text-midnight">السبب</span>
              <Input
                value={suspendReason}
                onChange={(e) => setSuspendReason(e.target.value)}
                placeholder="سبب التعليق للسجل الداخلي"
              />
            </label>
            <div className="mt-5 flex gap-2">
              <Button
                type="button"
                disabled={!suspendReason.trim() || mutation.isPending}
                onClick={() =>
                  mutation.mutate({
                    type: 'suspend',
                    id: suspendTarget.id,
                    reason: suspendReason.trim(),
                  })
                }
              >
                تأكيد التعليق
              </Button>
              <Button
                type="button"
                variant="secondary"
                onClick={() => {
                  setSuspendTarget(null);
                  setSuspendReason('');
                }}
              >
                إلغاء
              </Button>
            </div>
          </Card>
        </div>
      ) : null}
    </div>
  );
}

function motionHeader() {
  return (
    <div>
      <h2 className="text-2xl font-bold text-midnight">المتاجر</h2>
      <p className="mt-1 text-sm text-slate">اعتماد المتاجر الجديدة وإدارة حالة المنصة.</p>
    </div>
  );
}

function motionPagination({
  count,
  page,
  prevPage,
  nextPage,
  onPage,
}: {
  count?: number;
  page: number;
  prevPage: number | null;
  nextPage: number | null;
  onPage: (page: number) => void;
}) {
  return (
    <div className="flex items-center justify-between gap-3 pt-2 text-sm text-slate">
      <span>
        {typeof count === 'number' ? `الإجمالي: ${count}` : null}
        {typeof count === 'number' ? ` · الصفحة ${page}` : `الصفحة ${page}`}
      </span>
      <div className="flex gap-2">
        <Button
          type="button"
          variant="secondary"
          disabled={!prevPage || page <= 1}
          onClick={() => onPage(Math.max(1, page - 1))}
        >
          السابق
        </Button>
        <Button
          type="button"
          variant="secondary"
          disabled={!nextPage}
          onClick={() => nextPage && onPage(nextPage)}
        >
          التالي
        </Button>
      </div>
    </div>
  );
}