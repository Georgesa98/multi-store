import type { ReactNode } from 'react';

import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';

export function QueryState({
  loading,
  error,
  isEmpty,
  onRetry,
  children,
  emptyMessage = 'لا توجد نتائج.',
}: {
  loading: boolean;
  error: Error | null;
  isEmpty: boolean;
  onRetry?: () => void;
  children: ReactNode;
  emptyMessage?: string;
}) {
  if (loading) {
    return (
      <Card className="py-12 text-center text-sm text-slate">جاري التحميل…</Card>
    );
  }

  if (error) {
    const message = error instanceof Error ? error.message : 'تعذّر تحميل البيانات.';
    return (
      <Card className="space-y-3 py-8 text-center">
        <p className="text-sm text-red-800">{message}</p>
        {onRetry ? (
          <Button type="button" variant="secondary" onClick={onRetry}>
            إعادة المحاولة
          </Button>
        ) : null}
      </Card>
    );
  }

  if (isEmpty) {
    return (
      <Card className="py-12 text-center text-sm text-slate">{emptyMessage}</Card>
    );
  }

  return <>{children}</>;
}