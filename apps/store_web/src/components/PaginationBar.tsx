import { Button } from '@/components/ui/button';

export function PaginationBar({
  page,
  count,
  hasPrevious,
  hasNext,
  onPage,
}: {
  page: number;
  count?: number;
  hasPrevious: boolean;
  hasNext: boolean;
  onPage: (page: number) => void;
}) {
  return (
    <div className="flex items-center justify-between gap-3 pt-2 text-sm text-slate">
      <span>
        {typeof count === 'number' ? `الإجمالي: ${count} · ` : ''}
        الصفحة {page}
      </span>
      <div className="flex gap-2">
        <Button
          type="button"
          variant="secondary"
          disabled={!hasPrevious}
          onClick={() => onPage(page - 1)}
        >
          السابق
        </Button>
        <Button
          type="button"
          variant="secondary"
          disabled={!hasNext}
          onClick={() => onPage(page + 1)}
        >
          التالي
        </Button>
      </div>
    </div>
  );
}