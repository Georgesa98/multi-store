import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';

import {
  adjustStock,
  createVariant,
  archiveProduct,
  getProduct,
  listCategories,
  patchProduct,
  patchVariant,
} from '@/api/dashboard-catalog';
import { ProductImagesPanel } from '@/components/ProductImagesPanel';
import { productStatusLabel } from '@/lib/labels';
import type { ProductStatus } from '@/api/models';
import { Select } from '@/components/ui/select';
import { QueryState } from '@/components/QueryState';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';
import { useStoreAdmin } from '@/hooks/useStoreAdmin';
import { formatMoney } from '@/lib/format';

export function ProductDetailPage() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const canWrite = useStoreAdmin();
  const qc = useQueryClient();
  const categories = useQuery({ queryKey: ['dashboard', 'categories'], queryFn: listCategories });
  const [label, setLabel] = useState('');
  const [price, setPrice] = useState('');

  const query = useQuery({
    queryKey: ['dashboard', 'product', id],
    queryFn: () => getProduct(id!),
    enabled: Boolean(id),
  });

  const product = query.data;

  const saveMeta = useMutation({
    mutationFn: (body: Parameters<typeof patchProduct>[1]) => patchProduct(id!, body),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['dashboard', 'product', id] }),
  });

  const addVariant = useMutation({
    mutationFn: () => createVariant(id!, { label, price }),
    onSuccess: () => {
      setLabel('');
      setPrice('');
      void qc.invalidateQueries({ queryKey: ['dashboard', 'product', id] });
    },
  });

  const stock = useMutation({
    mutationFn: ({ variantId, delta }: { variantId: string; delta: number }) =>
      adjustStock(variantId, {
        delta,
        reason: delta >= 0 ? 'restock' : 'manual',
        note: 'من اللوحة',
      }),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['dashboard', 'product', id] }),
  });

  const remove = useMutation({
    mutationFn: () => archiveProduct(id!),
    onSuccess: () => {
      void qc.invalidateQueries({ queryKey: ['dashboard', 'products'] });
      navigate('/dashboard/products', { replace: true });
    },
  });

  return (
    <div className="space-y-5">
      <Link to="/dashboard/products" className="text-sm font-medium text-cyan-ink hover:underline">
        ← المنتجات
      </Link>
      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={!product} onRetry={() => void query.refetch()}>
        {product ? (
          <>
            <h2 className="text-2xl font-bold text-midnight">{product.name}</h2>

            <ProductImagesPanel productId={product.id} images={product.images} canWrite={canWrite} />

            {canWrite ? (
              <Card className="space-y-3">
                <Input
                  defaultValue={product.name}
                  onBlur={(e) => saveMeta.mutate({ name: e.target.value })}
                />
                <Textarea
                  defaultValue={product.description}
                  onBlur={(e) => saveMeta.mutate({ description: e.target.value })}
                />
                <label className="block space-y-1 text-sm">
                  <span className="text-slate">القسم</span>
                  <Select
                    defaultValue={product.category ?? ''}
                    onChange={(e) => saveMeta.mutate({ category: e.target.value || null })}
                  >
                    <option value="">بدون قسم</option>
                    {(categories.data ?? []).map((c) => (
                      <option key={c.id} value={c.id}>
                        {c.name}
                      </option>
                    ))}
                  </Select>
                </label>
                <label className="block space-y-1 text-sm">
                  <span className="text-slate">حالة العرض ({productStatusLabel[product.status]})</span>
                  <Select
                    defaultValue={product.status}
                    onChange={(e) => saveMeta.mutate({ status: e.target.value })}
                  >
                    {(Object.keys(productStatusLabel) as ProductStatus[]).map((k) => (
                      <option key={k} value={k}>
                        {productStatusLabel[k]}
                      </option>
                    ))}
                  </Select>
                </label>
                <label className="flex items-center gap-2 text-sm">
                  <input
                    type="checkbox"
                    defaultChecked={product.is_available}
                    onChange={(e) => saveMeta.mutate({ is_available: e.target.checked })}
                  />
                  متاح للطلب
                </label>
              </Card>
            ) : (
              <Card>
                <p className="text-sm text-slate">{product.description}</p>
              </Card>
            )}

            <Card className="overflow-hidden p-0">
              <table className="min-w-full text-sm">
                <thead className="bg-mist text-slate">
                  <tr>
                    <th className="px-4 py-3 text-start">الخيار</th>
                    <th className="px-4 py-3 text-start">SKU</th>
                    <th className="px-4 py-3 text-start">السعر</th>
                    <th className="px-4 py-3 text-start">المخزون</th>
                    {canWrite ? <th className="px-4 py-3 text-start" /> : null}
                  </tr>
                </thead>
                <tbody className="divide-y divide-line">
                  {product.variants.map((v) => (
                    <tr key={v.id}>
                      <td className="px-4 py-3">{v.label || 'افتراضي'}</td>
                      <td className="px-4 py-3" dir="ltr">
                        {v.sku}
                      </td>
                      <td className="px-4 py-3">
                        {canWrite ? (
                          <Input
                            className="max-w-[120px]"
                            defaultValue={v.price}
                            onBlur={(e) => patchVariant(v.id, { price: e.target.value }).then(() => qc.invalidateQueries({ queryKey: ['dashboard', 'product', id] }))}
                          />
                        ) : (
                          formatMoney(v.price, 'SYP')
                        )}
                      </td>
                      <td className="px-4 py-3">{v.stock_qty}</td>
                      {canWrite ? (
                        <td className="px-4 py-3">
                          <p className="flex gap-1">
                            <Button type="button" variant="secondary" className="!text-xs !py-1.5 !px-2" onClick={() => stock.mutate({ variantId: v.id, delta: 1 })}>
                              +1
                            </Button>
                            <Button type="button" variant="secondary" className="!text-xs !py-1.5 !px-2" onClick={() => stock.mutate({ variantId: v.id, delta: -1 })}>
                              −1
                            </Button>
                          </p>
                        </td>
                      ) : null}
                    </tr>
                  ))}
                </tbody>
              </table>
            </Card>

            {canWrite ? (
              <Button
                type="button"
                variant="secondary"
                className="text-red-700"
                disabled={remove.isPending}
                onClick={() => {
                  if (window.confirm('أرشفة هذا المنتج؟ لن يظهر في الكتالوج النشط.')) remove.mutate();
                }}
              >
                أرشفة المنتج
              </Button>
            ) : null}

            {canWrite ? (
              <Card className="flex flex-wrap items-end gap-3">
                <Input placeholder="تسمية الخيار" value={label} onChange={(e) => setLabel(e.target.value)} className="flex-1" />
                <Input placeholder="السعر" value={price} onChange={(e) => setPrice(e.target.value)} className="w-32" dir="ltr" />
                <Button type="button" disabled={!label || !price} onClick={() => addVariant.mutate()}>
                  إضافة خيار
                </Button>
              </Card>
            ) : null}
          </>
        ) : null}
      </QueryState>
    </div>
  );
}