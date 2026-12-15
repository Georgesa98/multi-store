import { useInfiniteQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';

import {
  cancelOrder,
  confirmOrder,
  cursorFromNextUrl,
  listDashboardOrders,
  preparingOrder,
  readyOrder,
} from '@/api/dashboard-orders';
import type { OrderStatus, OrderSummary } from '@/api/models';
import { ApiError } from '@/api/types';
import { OrderWorkflowActions, type OrderWorkflowAction } from '@/components/OrderWorkflowActions';
import { useStoreAdmin } from '@/hooks/useStoreAdmin';
import { QueryState } from '@/components/QueryState';
import { StatusBadge } from '@/components/StatusBadge';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Select } from '@/components/ui/select';
import { formatDateTime, formatMoney } from '@/lib/format';
import { ORDER_STATUS_OPTIONS, orderStatusLabel } from '@/lib/labels';

export function OrdersPage() {
  const canWrite = useStoreAdmin();
  const queryClient = useQueryClient();

  const [status, setStatus] = useState<'' | OrderStatus>('');
  const [q, setQ] = useState('');
  const [search, setSearch] = useState('');

  const query = useInfiniteQuery({
    queryKey: ['dashboard', 'orders', { status, q }],
    queryFn: ({ pageParam }) =>
      listDashboardOrders({
        cursor: pageParam as string | undefined,
        status: status || undefined,
        q: q || undefined,
      }),
    initialPageParam: undefined as string | undefined,
    getNextPageParam: (last) => cursorFromNextUrl(last.next) ?? undefined,
  });

  const orders = useMemo(
    () => query.data?.pages.flatMap((page) => page.results) ?? [],
    [query.data],
  );

  const transition = useMutation({
    mutationFn: async (action: { type: OrderWorkflowAction; id: string }) => {
      switch (action.type) {
        case 'confirm':
          return confirmOrder(action.id);
        case 'preparing':
          return preparingOrder(action.id);
        case 'ready':
          return readyOrder(action.id);
        case 'cancel': {
          const note = window.prompt('سبب الإلغاء (اختياري):') ?? '';
          return cancelOrder(action.id, note);
        }
      }
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: ['dashboard', 'orders'] });
    },
  });

  const actionError =
    transition.error instanceof ApiError ? transition.error.message : null;

  return (
    <div className="space-y-5">
      {motionHeader()}

      <Card className="flex flex-col gap-3 p-4 lg:flex-row lg:items-end">
        <label className="flex flex-1 flex-col gap-1.5">
          <span className="text-sm font-medium text-midnight">بحث</span>
          <Input
            placeholder="رقم الطلب أو الزبون"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            onKeyDown={(e) => {
              if (e.key === 'Enter') setQ(search.trim());
            }}
          />
        </label>
        <label className="flex flex-col gap-1.5 lg:w-52">
          <span className="text-sm font-medium text-midnight">الحالة</span>
          <Select
            value={status}
            onChange={(e) => {
              setStatus(e.target.value as '' | OrderStatus);
            }}
          >
            {ORDER_STATUS_OPTIONS.map((opt) => (
              <option key={opt.value || 'all'} value={opt.value}>
                {opt.label}
              </option>
            ))}
          </Select>
        </label>
        <Button type="button" onClick={() => setQ(search.trim())}>
          تطبيق
        </Button>
      </Card>

      {!canWrite ? (
        <p className="rounded-xl bg-mist px-3 py-2 text-sm text-slate">
          أنت بصلاحية فريق المتجر: مشاهدة الطلبات فقط. التأكيد والإلغاء يحتاجان مدير المتجر.
        </p>
      ) : null}

      {actionError ? (
        <p className="rounded-xl bg-red-50 px-3 py-2 text-sm text-red-800" role="alert">
          {actionError}
        </p>
      ) : null}

      <QueryState
        loading={query.isLoading}
        error={query.error ? (query.error instanceof Error ? query.error : new Error('تعذّر تحميل الطلبات')) : null}
        isEmpty={!query.isLoading && orders.length === 0}
        onRetry={() => void query.refetch()}
        emptyMessage="لا توجد طلبات لهذا البحث."
      >
        <div className="overflow-hidden rounded-2xl border border-line bg-white shadow-sm">
          <div className="overflow-x-auto">
            <table className="min-w-full text-sm">
              <thead className="bg-mist text-slate">
                <tr>
                  <th className="px-4 py-3 text-start font-semibold">الطلب</th>
                  <th className="px-4 py-3 text-start font-semibold">الزبون</th>
                  <th className="px-4 py-3 text-start font-semibold">الحالة</th>
                  <th className="px-4 py-3 text-start font-semibold">المبلغ</th>
                  <th className="px-4 py-3 text-start font-semibold">التاريخ</th>
                  <th className="px-4 py-3 text-start font-semibold">معالجة</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-line">
                {orders.map((order) => (
                  <OrderRow
                    key={order.id}
                    order={order}
                    canWrite={canWrite}
                    busy={transition.isPending}
                    onAction={(type) => transition.mutate({ type, id: order.id })}
                  />
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {query.hasNextPage ? (
          <div className="flex justify-center pt-2">
            <Button
              type="button"
              variant="secondary"
              disabled={query.isFetchingNextPage}
              onClick={() => void query.fetchNextPage()}
            >
              {query.isFetchingNextPage ? 'جاري التحميل…' : 'المزيد'}
            </Button>
          </div>
        ) : null}
      </QueryState>
    </div>
  );
}

function OrderRow({
  order,
  canWrite,
  busy,
  onAction,
}: {
  order: OrderSummary;
  canWrite: boolean;
  busy: boolean;
  onAction: (type: OrderWorkflowAction) => void;
}) {
  return (
    <tr className="hover:bg-mist/60">
      <td className="px-4 py-3 font-semibold text-midnight" dir="ltr">
        <Link to={`/dashboard/orders/${order.id}`} className="text-cyan-ink hover:underline">
          {order.number}
        </Link>
      </td>
      <td className="px-4 py-3">
        <div className="font-medium text-midnight">{order.customer.full_name}</div>
        <div className="text-xs text-slate" dir="ltr">
          {order.customer.phone}
        </div>
      </td>
      <td className="px-4 py-3">
        <StatusBadge label={orderStatusLabel[order.status]} statusKey={order.status} />
      </td>
      <td className="px-4 py-3 font-medium text-midnight">
        {formatMoney(order.total, order.currency)}
      </td>
      <td className="px-4 py-3 text-slate">{formatDateTime(order.created_at)}</td>
      <td className="px-4 py-3">
        {canWrite ? (
          <OrderWorkflowActions status={order.status} busy={busy} compact onAction={onAction} />
        ) : (
          <Link to={`/dashboard/orders/${order.id}`} className="text-xs font-semibold text-cyan-ink hover:underline">
            عرض
          </Link>
        )}
      </td>
    </tr>
  );
}

function motionHeader() {
  return (
    <div>
      <h2 className="text-2xl font-bold text-midnight">الطلبات</h2>
      <p className="mt-1 text-sm text-slate">
        تأكيد الطلبات وتحديث الحالة حتى يصبح جاهزاً للتوصيل.
      </p>
    </div>
  );
}