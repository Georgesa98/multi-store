import { useQuery } from '@tanstack/react-query';
import { useState } from 'react';
import { Link } from 'react-router-dom';

import { useStoreAdmin } from '@/hooks/useStoreAdmin';

import { listProducts } from '@/api/dashboard-catalog';
import { QueryState } from '@/components/QueryState';
import { StatusBadge } from '@/components/StatusBadge';
import { PaginationBar } from '@/components/PaginationBar';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Select } from '@/components/ui/select';
import { pageFromNextUrl } from '@/api/pagination';
import { productStatusLabel } from '@/lib/labels';
import { mediaUrl } from '@/lib/config';

export function ProductsPage() {
  const canWrite = useStoreAdmin();
  const [page, setPage] = useState(1);
  const [q, setQ] = useState('');
  const [search, setSearch] = useState('');
  const [status, setStatus] = useState('');

  const query = useQuery({
    queryKey: ['dashboard', 'products', page, search, status],
    queryFn: () => listProducts({ page, q: search || undefined, status: status || undefined }),
  });

  const products = query.data?.results ?? [];

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-end justify-between gap-3">
        <div>
          <h2 className="text-2xl font-bold text-midnight">المنتجات</h2>
          <p className="mt-1 text-sm text-slate">أضف منتجات، عدّل الأسعار والمخزون، وارفع الصور.</p>
        </div>
        {canWrite ? (
          <Link to="/dashboard/products/new">
            <Button type="button">+ منتج جديد</Button>
          </Link>
        ) : null}
      </div>

      <Card className="flex flex-col gap-3 p-4 sm:flex-row sm:items-end">
        <Input placeholder="بحث" value={q} onChange={(e) => setQ(e.target.value)} className="flex-1" />
        <Select value={status} onChange={(e) => setStatus(e.target.value)} className="sm:w-40">
          <option value="">كل الحالات</option>
          <option value="active">نشط</option>
          <option value="draft">مسودّة</option>
          <option value="archived">مؤرشف</option>
        </Select>
        <Button type="button" onClick={() => { setSearch(q.trim()); setPage(1); }}>
          تطبيق
        </Button>
      </Card>

      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={!products.length} onRetry={() => void query.refetch()}>
        <div className="overflow-hidden rounded-2xl border border-line bg-white shadow-sm">
          <table className="min-w-full text-sm">
            <thead className="bg-mist text-slate">
              <tr>
                <th className="px-4 py-3 text-start w-16" />
                <th className="px-4 py-3 text-start">المنتج</th>
                <th className="px-4 py-3 text-start">القسم</th>
                <th className="px-4 py-3 text-start">الحالة</th>
                <th className="px-4 py-3 text-start">المبيعات</th>
                <th className="px-4 py-3 text-start" />
              </tr>
            </thead>
            <tbody className="divide-y divide-line">
              {products.map((p) => (
                <tr key={p.id} className="hover:bg-mist/60">
                  <td className="px-2 py-3">
                    {p.images[0] ? (
                      <img src={mediaUrl(p.images[0].image)} alt="" className="size-11 rounded-lg object-cover" />
                    ) : (
                      <span className="flex size-11 items-center justify-center rounded-lg bg-mist text-xs text-slate">—</span>
                    )}
                  </td>
                  <td className="px-4 py-3 font-medium text-midnight">{p.name}</td>
                  <td className="px-4 py-3 text-slate">{p.category_name || '—'}</td>
                  <td className="px-4 py-3">
                    <StatusBadge label={productStatusLabel[p.status]} statusKey={p.status} />
                  </td>
                  <td className="px-4 py-3">{p.sold_count}</td>
                  <td className="px-4 py-3 text-end">
                    <Link to={`/dashboard/products/${p.id}`} className="text-cyan-ink font-semibold hover:underline">
                      تفاصيل
                    </Link>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <PaginationBar
          page={page}
          count={query.data?.count}
          hasPrevious={page > 1}
          hasNext={Boolean(pageFromNextUrl(query.data?.next ?? null))}
          onPage={setPage}
        />
      </QueryState>
    </div>
  );
}