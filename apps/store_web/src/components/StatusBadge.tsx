import { cn } from '@/lib/utils';

const tone: Record<string, string> = {
  pending: 'bg-amber-50 text-amber-900 ring-amber-200',
  confirmed: 'bg-cyan-soft text-cyan-ink ring-cyan/30',
  preparing: 'bg-violet-50 text-violet-900 ring-violet-200',
  ready: 'bg-emerald-50 text-emerald-900 ring-emerald-200',
  assigned: 'bg-sky-50 text-sky-900 ring-sky-200',
  out_for_delivery: 'bg-sky-50 text-sky-900 ring-sky-200',
  delivered: 'bg-emerald-50 text-emerald-800 ring-emerald-200',
  cancelled: 'bg-red-50 text-red-800 ring-red-200',
  refunded: 'bg-slate/10 text-slate ring-line',
  active: 'bg-emerald-50 text-emerald-900 ring-emerald-200',
  suspended: 'bg-red-50 text-red-800 ring-red-200',
  closed: 'bg-slate/10 text-slate ring-line',
};

export function StatusBadge({
  label,
  statusKey,
}: {
  label: string;
  statusKey: string;
}) {
  return (
    <span
      className={cn(
        'inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-semibold ring-1 ring-inset',
        tone[statusKey] ?? 'bg-mist text-midnight ring-line',
      )}
    >
      {label}
    </span>
  );
}