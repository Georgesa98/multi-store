import { Card } from '@/components/ui/card';

export function StatCard({
  label,
  value,
  hint,
}: {
  label: string;
  value: string;
  hint?: string;
}) {
  return (
    <Card className="p-4">
      <p className="text-xs font-medium text-cyan-ink">{label}</p>
      <p className="mt-1 text-2xl font-bold text-midnight">{value}</p>
      {hint ? <p className="mt-1 text-xs text-slate">{hint}</p> : null}
    </Card>
  );
}