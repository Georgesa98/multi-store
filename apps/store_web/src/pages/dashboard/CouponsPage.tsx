import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';

import { createCoupon, deactivateCoupon, listCoupons } from '@/api/dashboard-more';
import { PaginationBar } from '@/components/PaginationBar';
import { QueryState } from '@/components/QueryState';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Select } from '@/components/ui/select';
import { pageFromNextUrl } from '@/api/pagination';
import { useStoreAdmin } from '@/hooks/useStoreAdmin';

export function CouponsPage() {
  const canWrite = useStoreAdmin();
  const [page, setPage] = useState(1);
  const [code, setCode] = useState('');
  const [value, setValue] = useState('');
  const [discountType, setDiscountType] = useState<'percent' | 'fixed'>('percent');
  const qc = useQueryClient();

  const query = useQuery({
    queryKey: ['dashboard', 'coupons', page],
    queryFn: () => listCoupons(page),
  });

  const create = useMutation({
    mutationFn: () =>
      createCoupon({ code: code.trim().toUpperCase(), discount_type: discountType, value, is_active: true }),
    onSuccess: () => {
      setCode('');
      setValue('');
      void qc.invalidateQueries({ queryKey: ['dashboard', 'coupons'] });
    },
  });

  const deactivate = useMutation({
    mutationFn: (id: string) => deactivateCoupon(id),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['dashboard', 'coupons'] }),
  });

  const rows = query.data?.results ?? [];

  return (
    <div className="space-y-5">
      <h2 className="text-2xl font-bold text-midnight">القسائم</h2>
      {canWrite ? (
        <Card className="flex flex-wrap gap-3 p-4">
          <Input placeholder="الرمز" value={code} onChange={(e) => setCode(e.target.value)} className="w-32" dir="ltr" />
          <Select value={discountType} onChange={(e) => setDiscountType(e.target.value as 'percent' | 'fixed')}>
            <option value="percent">نسبة</option>
            <option value="fixed">مبلغ ثابت</option>
          </Select>
          <Input placeholder="القيمة" value={value} onChange={(e) => setValue(e.target.value)} className="w-28" dir="ltr" />
          <Button type="button" disabled={!code || !value} onClick={() => create.mutate()}>
            إنشاء
          </Button>
        </Card>
      ) : null}
      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={!rows.length} onRetry={() => void query.refetch()}>
        <div className="space-y-2">
          {rows.map((c) => (
            <Card key={c.id} className="flex flex-wrap items-center justify-between gap-2 p-4">
              <CouponMeta code={c.code} type={c.discount_type} value={c.value} used={c.used_count} active={c.is_active} />
              {canWrite && c.is_active ? (
                <Button type="button" variant="secondary" className="!text-xs" onClick={() => deactivate.mutate(c.id)}>
                  إيقاف
                </Button>
              ) : null}
            </Card>
          ))}
        </div>
        <PaginationBar page={page} count={query.data?.count} hasPrevious={page > 1} hasNext={Boolean(pageFromNextUrl(query.data?.next ?? null))} onPage={setPage} />
      </QueryState>
    </div>
  );
}

function CouponMeta({
  code,
  type,
  value,
  used,
  active,
}: {
  code: string;
  type: string;
  value: string;
  used: number;
  active: boolean;
}) {
  return (
    <div>
      <p className="font-bold text-midnight" dir="ltr">
        {code}
      </p>
      <p className="text-sm text-slate">
        {type === 'percent' ? `${value}%` : value} · استخدم {used} مرات · {active ? 'فعّال' : 'موقوف'}
      </p>
    </div>
  );
}