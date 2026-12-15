import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';

import { createProduct, listCategories } from '@/api/dashboard-catalog';
import { ApiError } from '@/api/types';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Select } from '@/components/ui/select';
import { Textarea } from '@/components/ui/textarea';
import { useStoreAdmin } from '@/hooks/useStoreAdmin';

export function ProductNewPage() {
  const canWrite = useStoreAdmin();
  const navigate = useNavigate();
  const qc = useQueryClient();
  const categories = useQuery({ queryKey: ['dashboard', 'categories'], queryFn: listCategories });

  const [name, setName] = useState('');
  const [category, setCategory] = useState('');
  const [description, setDescription] = useState('');
  const [price, setPrice] = useState('');
  const [stockQty, setStockQty] = useState('0');
  const [status, setStatus] = useState<'draft' | 'active'>('active');

  const create = useMutation({
    mutationFn: () =>
      createProduct({
        name: name.trim(),
        category: category || null,
        description: description.trim(),
        status,
        is_available: true,
        price: price.trim() || null,
        stock_qty: Number.parseInt(stockQty, 10) || 0,
      }),
    onSuccess: (product) => {
      void qc.invalidateQueries({ queryKey: ['dashboard', 'products'] });
      navigate(`/dashboard/products/${product.id}`, { replace: true });
    },
  });

  const err = create.error instanceof ApiError ? create.error.message : null;

  if (!canWrite) {
    return (
      <div className="space-y-4">
        <Link to="/dashboard/products" className="text-sm font-medium text-cyan-ink hover:underline">
          ← المنتجات
        </Link>
        <p className="text-slate">إضافة المنتجات متاحة لمدير المتجر فقط.</p>
      </div>
    );
  }

  return (
    <div className="space-y-5">
      <Link to="/dashboard/products" className="text-sm font-medium text-cyan-ink hover:underline">
        ← المنتجات
      </Link>
      <NewProductHeader />
      <Card className="max-w-xl space-y-4">
        <label className="block space-y-1.5 text-sm">
          <span className="font-medium text-midnight">اسم المنتج *</span>
          <Input value={name} onChange={(e) => setName(e.target.value)} placeholder="مثال: بيتزا مارجريتا" />
        </label>
        <label className="block space-y-1.5 text-sm">
          <span className="font-medium text-midnight">القسم</span>
          <Select value={category} onChange={(e) => setCategory(e.target.value)}>
            <option value="">بدون قسم</option>
            {(categories.data ?? []).map((c) => (
              <option key={c.id} value={c.id}>
                {c.name}
              </option>
            ))}
          </Select>
        </label>
        <label className="block space-y-1.5 text-sm">
          <span className="font-medium text-midnight">الوصف</span>
          <Textarea value={description} onChange={(e) => setDescription(e.target.value)} rows={3} />
        </label>
        <div className="grid gap-3 sm:grid-cols-2">
          <label className="block space-y-1.5 text-sm">
            <span className="font-medium text-midnight">السعر (SYP)</span>
            <Input value={price} onChange={(e) => setPrice(e.target.value)} placeholder="25000" dir="ltr" />
          </label>
          <label className="block space-y-1.5 text-sm">
            <span className="font-medium text-midnight">المخزون</span>
            <Input value={stockQty} onChange={(e) => setStockQty(e.target.value)} type="number" min={0} dir="ltr" />
          </label>
        </div>
        <label className="block space-y-1.5 text-sm">
          <span className="font-medium text-midnight">الحالة</span>
          <Select value={status} onChange={(e) => setStatus(e.target.value as 'draft' | 'active')}>
            <option value="active">نشط — يظهر للزبائن</option>
            <option value="draft">مسودّة — للمراجعة لاحقاً</option>
          </Select>
        </label>
        {err ? <p className="rounded-xl bg-red-50 px-3 py-2 text-sm text-red-800">{err}</p> : null}
        <Button type="button" disabled={!name.trim() || create.isPending} onClick={() => create.mutate()}>
          {create.isPending ? 'جاري الحفظ…' : 'حفظ المنتج'}
        </Button>
      </Card>
    </div>
  );
}

function NewProductHeader() {
  return (
    <div>
      <h2 className="text-2xl font-bold text-midnight">منتج جديد</h2>
      <p className="mt-1 text-sm text-slate">أضف الاسم والسعر والمخزون؛ يمكنك تعديل الصور والخيارات بعد الحفظ.</p>
    </div>
  );
}