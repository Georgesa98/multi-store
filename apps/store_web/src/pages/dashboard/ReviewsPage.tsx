import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';

import type { Review } from '@/api/models';
import { listReviews, replyToReview } from '@/api/dashboard-more';
import { pageFromNextUrl } from '@/api/pagination';
import { PaginationBar } from '@/components/PaginationBar';
import { QueryState } from '@/components/QueryState';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Textarea } from '@/components/ui/textarea';
import { useStoreAdmin } from '@/hooks/useStoreAdmin';
import { formatDateTime } from '@/lib/format';

export function ReviewsPage() {
  const canWrite = useStoreAdmin();
  const [page, setPage] = useState(1);
  const qc = useQueryClient();

  const query = useQuery({
    queryKey: ['dashboard', 'reviews', page],
    queryFn: () => listReviews(page),
  });

  const reply = useMutation({
    mutationFn: ({ id, text }: { id: string; text: string }) => replyToReview(id, text),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['dashboard', 'reviews'] }),
  });

  const rows = query.data?.results ?? [];

  return (
    <div className="space-y-5">
      <h2 className="text-2xl font-bold text-midnight">التقييمات</h2>
      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={!rows.length} onRetry={() => void query.refetch()}>
        <div className="space-y-3">
          {rows.map((r) => (
            <ReviewCard key={r.id} review={r} canWrite={canWrite} onReply={(text) => reply.mutate({ id: r.id, text })} />
          ))}
        </div>
        <PaginationBar page={page} count={query.data?.count} hasPrevious={page > 1} hasNext={Boolean(pageFromNextUrl(query.data?.next ?? null))} onPage={setPage} />
      </QueryState>
    </div>
  );
}

function ReviewCard({
  review: r,
  canWrite,
  onReply,
}: {
  review: Review;
  canWrite: boolean;
  onReply: (text: string) => void;
}) {
  const [text, setText] = useState(r.store_reply || '');
  return (
    <Card className="space-y-2">
      <div className="flex flex-wrap justify-between gap-2 text-sm">
        <span className="font-semibold text-midnight">{r.product_name}</span>
        <span className="text-slate">{formatDateTime(r.created_at)}</span>
        <span>
          {r.rating}★ — {r.customer_name}
        </span>
      </div>
      <p className="text-sm text-slate">{r.comment}</p>
      {r.store_reply ? <p className="text-sm text-cyan-ink">ردّك: {r.store_reply}</p> : null}
      {canWrite && !r.replied_at ? (
        <div className="flex flex-col gap-2 sm:flex-row">
          <Textarea value={text} onChange={(e) => setText(e.target.value)} placeholder="رد المتجر" />
          <Button type="button" disabled={!text.trim()} onClick={() => onReply(text.trim())}>
            إرسال الرد
          </Button>
        </div>
      ) : null}
    </Card>
  );
}
