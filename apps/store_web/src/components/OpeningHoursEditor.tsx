import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { useEffect, useState } from 'react';

import { getOpeningHours, replaceOpeningHours } from '@/api/dashboard-partners';
import type { OpeningHoursInput } from '@/api/models';
import { ApiError } from '@/api/types';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { QueryState } from '@/components/QueryState';
import { timeToApi, timeToInput, WEEKDAYS } from '@/lib/weekdays';

function defaultRows(): OpeningHoursInput[] {
  return WEEKDAYS.map((d) => ({
    weekday: d.weekday,
    open_time: '09:00:00',
    close_time: '23:00:00',
    is_closed: false,
  }));
}

export function OpeningHoursEditor({ canWrite }: { canWrite: boolean }) {
  const qc = useQueryClient();
  const query = useQuery({ queryKey: ['dashboard', 'opening-hours'], queryFn: getOpeningHours });
  const [rows, setRows] = useState<OpeningHoursInput[]>(defaultRows());

  useEffect(() => {
    if (query.data?.length) {
      const sorted = [...query.data].sort((a, b) => a.weekday - b.weekday);
      setRows(
        sorted.map((r) => ({
          weekday: r.weekday,
          open_time: r.open_time,
          close_time: r.close_time,
          is_closed: r.is_closed,
        })),
      );
    }
  }, [query.data]);

  const save = useMutation({
    mutationFn: () =>
      replaceOpeningHours(
        rows.map((r) => ({
          ...r,
          open_time: timeToApi(timeToInput(r.open_time)),
          close_time: timeToApi(timeToInput(r.close_time)),
        })),
      ),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['dashboard', 'opening-hours'] }),
  });

  const err = save.error instanceof ApiError ? save.error.message : null;

  const updateRow = (weekday: number, patch: Partial<OpeningHoursInput>) => {
    setRows((prev) => prev.map((r) => (r.weekday === weekday ? { ...r, ...patch } : r)));
  };

  return (
    <Card className="space-y-4">
      <div>
        <h3 className="font-semibold text-midnight">ساعات العمل</h3>
        <p className="text-sm text-slate">يحدد متى يظهر المتجر «مفتوح» للزبائن (0 = الإثنين).</p>
      </div>
      <QueryState loading={query.isLoading} error={query.error as Error | null} isEmpty={false} onRetry={() => void query.refetch()}>
        <div className="space-y-2">
          {WEEKDAYS.map((day) => {
            const row = rows.find((r) => r.weekday === day.weekday) ?? defaultRows()[day.weekday];
            return (
              <div key={day.weekday} className="flex flex-wrap items-center gap-3 rounded-xl border border-line bg-mist/30 px-3 py-2 text-sm">
                <span className="w-20 font-medium text-midnight">{day.label}</span>
                <label className="flex items-center gap-2">
                  <input
                    type="checkbox"
                    checked={row.is_closed}
                    disabled={!canWrite}
                    onChange={(e) => updateRow(day.weekday, { is_closed: e.target.checked })}
                  />
                  مغلق
                </label>
                <input
                  type="time"
                  className="rounded-lg border border-line px-2 py-1"
                  disabled={!canWrite || row.is_closed}
                  value={timeToInput(row.open_time)}
                  onChange={(e) => updateRow(day.weekday, { open_time: timeToApi(e.target.value) })}
                />
                <span className="text-slate">إلى</span>
                <input
                  type="time"
                  className="rounded-lg border border-line px-2 py-1"
                  disabled={!canWrite || row.is_closed}
                  value={timeToInput(row.close_time)}
                  onChange={(e) => updateRow(day.weekday, { close_time: timeToApi(e.target.value) })}
                />
              </div>
            );
          })}
        </div>
        {canWrite ? (
          <div className="flex flex-wrap items-center gap-3 pt-2">
            <Button type="button" disabled={save.isPending} onClick={() => save.mutate()}>
              {save.isPending ? 'جاري الحفظ…' : 'حفظ ساعات العمل'}
            </Button>
            {save.isSuccess ? <span className="text-sm text-emerald-700">تم الحفظ.</span> : null}
          </div>
        ) : (
          <p className="text-xs text-slate">عرض فقط — التعديل لمدير المتجر.</p>
        )}
        {err ? <p className="text-sm text-red-700">{err}</p> : null}
      </QueryState>
    </Card>
  );
}