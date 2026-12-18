import type { OrderStatus } from '@/api/models';
import { Button } from '@/components/ui/button';

export type OrderWorkflowAction = 'confirm' | 'preparing' | 'ready' | 'cancel';

export function nextOrderAction(status: OrderStatus): 'confirm' | 'preparing' | 'ready' | null {
  switch (status) {
    case 'pending':
      return 'confirm';
    case 'confirmed':
      return 'preparing';
    case 'preparing':
      return 'ready';
    default:
      return null;
  }
}

const actionLabels: Record<'confirm' | 'preparing' | 'ready', string> = {
  confirm: 'تأكيد',
  preparing: 'تحضير',
  ready: 'جاهز للتوصيل',
};

export function OrderWorkflowActions({
  status,
  busy,
  onAction,
  compact,
}: {
  status: OrderStatus;
  busy?: boolean;
  onAction: (type: OrderWorkflowAction) => void;
  compact?: boolean;
}) {
  const next = nextOrderAction(status);
  const cancellable = ['pending', 'confirmed', 'preparing', 'ready'].includes(status);

  if (!next && !cancellable) {
    return <span className="text-xs text-slate">—</span>;
  }

  const btnClass = compact ? '!px-3 !py-1.5 !text-xs' : undefined;

  return (
    <div className="flex flex-wrap gap-2">
      {next ? (
        <Button type="button" className={btnClass} disabled={busy} onClick={() => onAction(next)}>
          {actionLabels[next]}
        </Button>
      ) : null}
      {cancellable ? (
        <Button type="button" variant="secondary" className={btnClass} disabled={busy} onClick={() => onAction('cancel')}>
          إلغاء
        </Button>
      ) : null}
    </div>
  );
}