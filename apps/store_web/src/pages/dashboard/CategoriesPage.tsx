import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';

import { createCategory, deleteCategory, listCategories } from '@/api/dashboard-catalog';
import { QueryState } from '@/components/QueryState';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { useStoreAdmin } from '@/hooks/useStoreAdmin';

export function CategoriesPage() {
  const canWrite = useStoreAdmin();
  const qc = useQueryClient();
  const [name, setName] = useState('');

  const query = useQuery({
    queryKey: ['dashboard', 'categories'],
    queryFn: listCategories,
  });

  const create = useMutation({
    mutationFn: () => createCategory({ name: name.trim() }),
    onSuccess: () => {
      setName('');
      void qc.invalidateQueries({ queryKey: ['dashboard', 'categories'] });
    },
  });

  const remove = useMutation({
    mutationFn: (id: string) => deleteCategory(id),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['dashboard', 'categories'] }),
  });

  const items = query.data ?? [];

  return (
    <div className="space-y-5">
      <h2 className="text-2xl font-bold text-midnight">الأقسام</h2>
      {canWrite ? (
        <Card className="flex flex-wrap gap-3 p-4">
          <Input className="flex-1" placeholder="اسم القسم" value={name} onChange={(e) => setName(e.target.value)} />
          <Button type="button" disabled={!name.trim()} onClick={() => create.mutate()}>
            إضافة
          </Button>
        </Card>
      ) : null}
      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={!items.length} onRetry={() => void query.refetch()}>
        <ul className="space-y-2">
          {items.map((c) => (
            <li key={c.id} className="flex items-center justify-between rounded-xl border border-line bg-white px-4 py-3">
              <span className="font-medium text-midnight">{c.name}</span>
              {canWrite ? (
                <Button type="button" variant="secondary" className="!text-xs" onClick={() => remove.mutate(c.id)}>
                  حذف
                </Button>
              ) : null}
            </li>
          ))}
        </ul>
      </QueryState>
    </div>
  );
}