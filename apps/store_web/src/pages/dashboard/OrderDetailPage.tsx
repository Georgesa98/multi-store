import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import type { ReactNode } from 'react';
import { Link, useParams } from 'react-router-dom';

import {
  cancelOrder,
  confirmOrder,
  getDashboardOrder,
  preparingOrder,
  readyOrder,
} from '@/api/dashboard-orders';
import type { OrderStatus } from '@/api/models';
import { ApiError } from '@/api/types';
import { QueryState } from '@/components/QueryState';
import { StatusBadge } from '@/components/StatusBadge';
import { Card } from '@/components/ui/card';
import { OrderWorkflowActions, type OrderWorkflowAction } from '@/components/OrderWorkflowActions';
import { useStoreAdmin } from '@/hooks/useStoreAdmin';
import { formatDateTime, formatMoney } from '@/lib/format';
import { orderStatusLabel } from '@/lib/labels';

export function OrderDetailPage() {
  const { id } = useParams<{ id: string }>();
  const canWrite = useStoreAdmin();
  const queryClient = useQueryClient();

  const query = useQuery({
    queryKey: ['dashboard', 'order', id],
    queryFn: () => getDashboardOrder(id!),
    enabled: Boolean(id),
  });

  const transition = useMutation({
    mutationFn: async (action: OrderWorkflowAction) => {
      if (!id) throw new Error('معرّف الطلب مفقود');
      if (action === 'cancel') {
        const note = window.prompt('سبب الإلغاء (اختياري):') ?? '';
        return cancelOrder(id, note);
      }
      if (action === 'confirm') return confirmOrder(id);
      if (action === 'preparing') return preparingOrder(id);
      return readyOrder(id);
    },
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: ['dashboard', 'order', id] });
      void queryClient.invalidateQueries({ queryKey: ['dashboard', 'orders'] });
    },
  });

  const order = query.data;
  const err = transition.error instanceof ApiError ? transition.error.message : null;

  return (
    <div className="space-y-5">
      <Link to="/dashboard/orders" className="text-sm font-medium text-cyan-ink hover:underline">
        ← العودة للطلبات
      </Link>

      <QueryState
        loading={query.isLoading}
        error={query.error instanceof Error ? query.error : null}
        isEmpty={!query.isLoading && !order}
        onRetry={() => void query.refetch()}
      >
        {order ? (
          <>
            {motionHeader(order.number, order.status)}
            {err ? (
              <p className="rounded-xl bg-red-50 px-3 py-2 text-sm text-red-800">{err}</p>
            ) : null}
            {canWrite ? (
              <Card className="space-y-2">
                <p className="text-sm font-medium text-midnight">معالجة الطلب</p>
                <OrderWorkflowActions status={order.status} busy={transition.isPending} onAction={(a) => transition.mutate(a)} />
              </Card>
            ) : (
              <p className="text-sm text-slate">عرض فقط — التأكيد والإلغاء لمدير المتجر.</p>
            )}

            <OrderDetails order={order} />
            <Card className="overflow-hidden p-0">
              <table className="min-w-full text-sm">
                <thead className="bg-mist text-slate">
                  <tr>
                    <th className="px-4 py-3 text-start">المنتج</th>
                    <th className="px-4 py-3 text-start">الكمية</th>
                    <th className="px-4 py-3 text-start">السعر</th>
                    <th className="px-4 py-3 text-start">الإجمالي</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-line">
                  {order.items.map((item) => (
                    <tr key={item.id}>
                      <td className="px-4 py-3">
                        <BadgeName primary={item.name_snapshot} secondary={item.variant_label_snapshot} />
                      </td>
                      <td className="px-4 py-3">{item.quantity}</td>
                      <td className="px-4 py-3">{formatMoney(item.unit_price, order.currency)}</td>
                      <td className="px-4 py-3 font-medium">
                        {formatMoney(item.line_total, order.currency)}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </Card>

            <Card>
              <h3 className="font-semibold text-midnight">سجل الحالة</h3>
              <ul className="mt-3 space-y-2 text-sm text-slate">
                {order.events.map((e) => (
                  <li key={e.id}>
                    {formatDateTime(e.created_at)} — {e.from_status || '—'} → {e.to_status}
                    {e.note ? ` (${e.note})` : ''}
                  </li>
                ))}
              </ul>
            </Card>
          </>
        ) : null}
      </QueryState>
    </div>
  );
}

function BadgeName({ primary, secondary }: { primary: string; secondary: string }) {
  return (
    <>
      <div className="font-medium text-midnight">{primary}</div>
      {secondary ? <div className="text-xs text-slate">{secondary}</div> : null}
    </>
  );
}

function motionHeader(number: string, status: OrderStatus) {
  return (
    <DetailHeaderRow>
      <h2 className="text-2xl font-bold text-midnight" dir="ltr">
        {number}
      </h2>
      <StatusBadge label={orderStatusLabel[status]} statusKey={status} />
    </DetailHeaderRow>
  );
}

function DetailHeaderRow({ children }: { children: ReactNode }) {
  return <div className="flex flex-wrap items-center gap-3">{children}</div>;
}

function OrderDetails({
  order,
}: {
  order: Awaited<ReturnType<typeof getDashboardOrder>>;
}) {
  return (
    <div className="grid gap-4 lg:grid-cols-2">
      <Card className="space-y-2 text-sm">
        <h3 className="font-semibold text-midnight">الزبون</h3>
        <p>{order.customer.full_name}</p>
        <p className="text-slate" dir="ltr">
          {order.customer.phone}
        </p>
        {order.customer_note ? (
          <p className="text-slate">ملاحظة: {order.customer_note}</p>
        ) : null}
      </Card>
      <Card className="space-y-1 text-sm">
        <h3 className="font-semibold text-midnight">الإجماليات</h3>
        <p>المجموع: {formatMoney(order.subtotal, order.currency)}</p>
        <p>التوصيل: {formatMoney(order.delivery_fee, order.currency)}</p>
        <p>خصم: {formatMoney(order.discount_total, order.currency)}</p>
        <p className="text-base font-bold text-midnight">
          الإجمالي: {formatMoney(order.total, order.currency)}
        </p>
        <p className="text-slate">{formatDateTime(order.created_at)}</p>
      </Card>
    </div>
  );
}
