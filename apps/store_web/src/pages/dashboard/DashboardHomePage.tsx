import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Link } from 'react-router-dom';

import {
  cancelOrder,
  confirmOrder,
  listDashboardOrders,
  preparingOrder,
  readyOrder,
} from '@/api/dashboard-orders';
import { getInsightSummary } from '@/api/dashboard-more';
import { getStore } from '@/api/dashboard-store';
import type { OrderSummary } from '@/api/models';
import { ApiError } from '@/api/types';
import { OrderWorkflowActions, type OrderWorkflowAction } from '@/components/OrderWorkflowActions';
import { StatCard } from '@/components/StatCard';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { useStoreAdmin } from '@/hooks/useStoreAdmin';
import { formatDateTime, formatMoney } from '@/lib/format';
import { orderStatusLabel } from '@/lib/labels';

const quickLinks = [
  { to: '/dashboard/products/new', label: '+ منتج جديد' },
  { to: '/dashboard/orders', label: 'كل الطلبات' },
  { to: '/dashboard/products', label: 'المنتجات' },
  { to: '/dashboard/categories', label: 'الأقسام' },
  { to: '/dashboard/partners', label: 'شركاء التوصيل' },
];

export function DashboardHomePage() {
  const canManageOrders = useStoreAdmin();
  const qc = useQueryClient();
  const store = useQuery({ queryKey: ['dashboard', 'store'], queryFn: getStore });
  const insights = useQuery({ queryKey: ['dashboard', 'insights', 'summary'], queryFn: () => getInsightSummary() });
  const pending = useQuery({
    queryKey: ['dashboard', 'orders', 'pending', 'home'],
    queryFn: () => listDashboardOrders({ status: 'pending', pageSize: 6 }),
  });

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
      void qc.invalidateQueries({ queryKey: ['dashboard', 'orders'] });
    },
  });

  const actionError = transition.error instanceof ApiError ? transition.error.message : null;
  const s = insights.data;
  const pendingRows = pending.data?.results ?? [];

  return (
    <div className="space-y-6">
      <div>
        <h2 className="text-2xl font-bold text-midnight">مرحباً{store.data ? `، ${store.data.name}` : ''}</h2>
        <p className="mt-1 text-slate">عالج الطلبات الجديدة وأدر الكتالوج من هنا.</p>
      </div>
      {s ? (
        <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
          <StatCard label="طلبات الفترة" value={String(s.orders)} />
          <StatCard label="صافي المبيعات" value={formatMoney(s.net_sales, 'SYP')} />
          <StatCard label="مُسلَّمة" value={String(s.orders_delivered)} />
          <StatCard label="متوسط الطلب" value={formatMoney(s.aov, 'SYP')} />
        </div>
      ) : null}

      <Card className="space-y-4">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <h3 className="font-semibold text-midnight">طلبات بانتظار التأكيد</h3>
            <p className="text-sm text-slate">اضغط تأكيد ثم تحضير ثم جاهز للتوصيل.</p>
          </div>
          <Link to="/dashboard/orders" className="text-sm font-semibold text-cyan-ink hover:underline">
            كل الطلبات
          </Link>
        </div>
        {actionError ? <p className="text-sm text-red-700">{actionError}</p> : null}
        {!canManageOrders ? (
          <p className="text-sm text-slate">معالجة الطلبات لمدير المتجر؛ يمكنك مشاهدة التفاصيل من صفحة الطلبات.</p>
        ) : null}
        {pending.isLoading ? <p className="text-sm text-slate">جاري التحميل…</p> : null}
        {!pending.isLoading && pendingRows.length === 0 ? (
          <p className="text-sm text-slate">لا طلبات معلّقة الآن.</p>
        ) : null}
        <ul className="space-y-2">
          {pendingRows.map((o) => (
            <PendingOrderRow
              key={o.id}
              order={o}
              canManage={canManageOrders}
              busy={transition.isPending}
              onAction={(type) => transition.mutate({ type, id: o.id })}
            />
          ))}
        </ul>
      </Card>

      <Card className="space-y-3">
        <p className="text-sm font-medium text-midnight">اختصارات</p>
        <div className="flex flex-wrap gap-3">
          {quickLinks.map((l) => (
            <Link key={l.to} to={l.to} className="text-sm font-semibold text-cyan-ink hover:underline">
              {l.label}
            </Link>
          ))}
        </div>
      </Card>
    </div>
  );
}

function PendingOrderRow({
  order,
  canManage,
  busy,
  onAction,
}: {
  order: OrderSummary;
  canManage: boolean;
  busy: boolean;
  onAction: (type: OrderWorkflowAction) => void;
}) {
  return (
    <li className="flex flex-col gap-2 rounded-xl border border-line bg-mist/30 px-4 py-3 sm:flex-row sm:items-center sm:justify-between">
      <div>
        <Link to={`/dashboard/orders/${order.id}`} className="font-semibold text-midnight hover:text-cyan-ink" dir="ltr">
          {order.number}
        </Link>
        <p className="text-sm text-slate">
          {order.customer.full_name} · {formatMoney(order.total, order.currency)} · {orderStatusLabel[order.status]}
        </p>
        <p className="text-xs text-slate">{formatDateTime(order.created_at)}</p>
      </div>
      {canManage ? <OrderWorkflowActions status={order.status} busy={busy} compact onAction={onAction} /> : null}
      {!canManage ? (
        <Link to={`/dashboard/orders/${order.id}`}>
          <Button type="button" variant="secondary" className="!text-xs">
            التفاصيل
          </Button>
        </Link>
      ) : null}
    </li>
  );
}