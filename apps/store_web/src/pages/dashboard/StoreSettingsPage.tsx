import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';

import { getStore, patchStore } from '@/api/dashboard-store';
import { QueryState } from '@/components/QueryState';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import { useStoreAdmin } from '@/hooks/useStoreAdmin';
import { OpeningHoursEditor } from '@/components/OpeningHoursEditor';
import { StatusBadge } from '@/components/StatusBadge';
import { storeStatusLabel } from '@/lib/labels';

export function StoreSettingsPage() {
  const canWrite = useStoreAdmin();
  const qc = useQueryClient();
  const query = useQuery({ queryKey: ['dashboard', 'store'], queryFn: getStore });

  const save = useMutation({
    mutationFn: patchStore,
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['dashboard', 'store'] }),
  });

  const store = query.data;

  return (
    <div className="space-y-5">
      <h2 className="text-2xl font-bold text-midnight">إعدادات المتجر</h2>
      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={!store} onRetry={() => void query.refetch()}>
        {store ? (
          <Card className="max-w-xl space-y-4">
            <div className="flex flex-wrap gap-2">
              <StatusBadge label={storeStatusLabel[store.status]} statusKey={store.status} />
              {store.is_open ? <span className="text-xs text-emerald-700">مفتوح الآن</span> : <span className="text-xs text-slate">مغلق</span>}
            </div>
            <Input defaultValue={store.name} disabled={!canWrite} onBlur={(e) => canWrite && save.mutate({ name: e.target.value })} />
            <Textarea defaultValue={store.description} disabled={!canWrite} onBlur={(e) => canWrite && save.mutate({ description: e.target.value })} />
            <Input defaultValue={store.phone} disabled={!canWrite} onBlur={(e) => canWrite && save.mutate({ phone: e.target.value })} />
            <Input defaultValue={store.address_text} disabled={!canWrite} onBlur={(e) => canWrite && save.mutate({ address_text: e.target.value })} />
            <label className="flex items-center gap-2 text-sm">
              <input
                type="checkbox"
                defaultChecked={store.is_accepting_orders}
                disabled={!canWrite}
                onChange={(e) => canWrite && save.mutate({ is_accepting_orders: e.target.checked })}
              />
              يقبل طلبات جديدة
            </label>
            {!canWrite ? <p className="text-xs text-slate">عرض فقط — التعديل لمدير المتجر.</p> : null}
            {save.isSuccess ? <p className="text-sm text-emerald-700">تم الحفظ.</p> : null}
            <Button type="button" variant="secondary" onClick={() => void query.refetch()}>
              تحديث
            </Button>
          </Card>
        ) : null}
      </QueryState>
      <OpeningHoursEditor canWrite={canWrite} />
    </div>
  );
}