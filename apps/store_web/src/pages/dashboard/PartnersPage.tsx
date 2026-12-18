import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useMemo, useState } from 'react';

import {
  createPartner,
  deactivatePartner,
  listContractableCompanies,
  listPartners,
  patchPartner,
} from '@/api/dashboard-partners';
import { ApiError } from '@/api/types';
import { QueryState } from '@/components/QueryState';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Select } from '@/components/ui/select';
import { useStoreAdmin } from '@/hooks/useStoreAdmin';
import { formatDateTime } from '@/lib/format';
import { storeStatusLabel } from '@/lib/labels';
import type { StoreStatus } from '@/api/models';

export function PartnersPage() {
  const canWrite = useStoreAdmin();
  const qc = useQueryClient();
  const [companyId, setCompanyId] = useState('');
  const [priority, setPriority] = useState('0');

  const partners = useQuery({ queryKey: ['dashboard', 'partners'], queryFn: () => listPartners() });
  const companies = useQuery({ queryKey: ['dashboard', 'companies'], queryFn: () => listContractableCompanies() });

  const add = useMutation({
    mutationFn: () =>
      createPartner({
        company_id: companyId,
        priority: Number.parseInt(priority, 10) || 0,
      }),
    onSuccess: () => {
      setCompanyId('');
      void qc.invalidateQueries({ queryKey: ['dashboard', 'partners'] });
    },
  });

  const patch = useMutation({
    mutationFn: (payload: { id: string; priority?: number; is_active?: boolean }) =>
      patchPartner(payload.id, { priority: payload.priority, is_active: payload.is_active }),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['dashboard', 'partners'] }),
  });

  const remove = useMutation({
    mutationFn: (id: string) => deactivatePartner(id),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['dashboard', 'partners'] }),
  });

  const partnerRows = partners.data?.results ?? [];
  const contractedIds = useMemo(() => new Set(partnerRows.filter((p) => p.is_active).map((p) => p.company.id)), [partnerRows]);
  const availableCompanies = (companies.data?.results ?? []).filter((c) => !contractedIds.has(c.id));

  const err =
    (add.error instanceof ApiError && add.error.message) ||
    (patch.error instanceof ApiError && patch.error.message) ||
    (remove.error instanceof ApiError && remove.error.message) ||
    null;

  return (
    <div className="space-y-5">
      <PartnersHeader />
      {err ? <p className="rounded-xl bg-red-50 px-3 py-2 text-sm text-red-800">{err}</p> : null}

      {canWrite ? (
        <Card className="flex flex-wrap items-end gap-3 p-4">
          <label className="min-w-[200px] flex-1 space-y-1 text-sm">
            <span className="font-medium text-midnight">شركة توصيل</span>
            <Select value={companyId} onChange={(e) => setCompanyId(e.target.value)}>
              <option value="">اختر شركة…</option>
              {availableCompanies.map((c) => (
                <option key={c.id} value={c.id}>
                  {c.name}
                </option>
              ))}
            </Select>
          </label>
          <label className="w-24 space-y-1 text-sm">
            <span className="font-medium text-midnight">الأولوية</span>
            <Input value={priority} onChange={(e) => setPriority(e.target.value)} type="number" min={0} dir="ltr" />
          </label>
          <Button type="button" disabled={!companyId || add.isPending} onClick={() => add.mutate()}>
            إضافة عقد
          </Button>
          <p className="w-full text-xs text-slate">أقل رقم = تُجرَّب أولاً عند طلب التوصيل.</p>
        </Card>
      ) : null}

      <QueryState
        loading={partners.isLoading}
        error={partners.error as Error | null}
        isEmpty={!partnerRows.length}
        onRetry={() => void partners.refetch()}
        emptyMessage="لا عقود توصيل بعد."
      >
        <ul className="space-y-2">
          {[...partnerRows].sort((a, b) => a.priority - b.priority).map((p) => (
            <li key={p.id} className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-line bg-white px-4 py-3">
              <div>
                <p className="font-semibold text-midnight">{p.company.name}</p>
                <p className="text-xs text-slate" dir="ltr">
                  {p.company.phone}
                </p>
                <p className="text-xs text-slate">
                  أولوية {p.priority} · {storeStatusLabel[p.company.status as StoreStatus]} ·{' '}
                  {formatDateTime(p.created_at)}
                </p>
              </div>
              <p className="text-sm">{p.is_active ? 'نشط' : 'موقوف'}</p>
              {canWrite ? (
                <div className="flex flex-wrap gap-2">
                  <Input
                    className="w-20 !py-1.5"
                    type="number"
                    min={0}
                    defaultValue={String(p.priority)}
                    onBlur={(e) => {
                      const n = Number.parseInt(e.target.value, 10);
                      if (Number.isFinite(n) && n !== p.priority) patch.mutate({ id: p.id, priority: n });
                    }}
                  />
                  <Button
                    type="button"
                    variant="secondary"
                    className="!text-xs"
                    disabled={patch.isPending}
                    onClick={() => patch.mutate({ id: p.id, is_active: !p.is_active })}
                  >
                    {p.is_active ? 'إيقاف' : 'تفعيل'}
                  </Button>
                  <Button type="button" variant="secondary" className="!text-xs text-red-700" disabled={remove.isPending} onClick={() => remove.mutate(p.id)}>
                    إنهاء العقد
                  </Button>
                </div>
              ) : null}
            </li>
          ))}
        </ul>
      </QueryState>
    </div>
  );
}

function PartnersHeader() {
  return (
    <div>
      <h2 className="text-2xl font-bold text-midnight">شركاء التوصيل</h2>
      <p className="mt-1 text-sm text-slate">الشركات المتعاقد معها لتوصيل طلبات متجرك، حسب الأولوية.</p>
    </div>
  );
}