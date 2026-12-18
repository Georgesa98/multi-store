import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useRef, useState } from 'react';

import { uploadProductImage } from '@/api/dashboard-catalog';
import type { ProductImage } from '@/api/models';
import { ApiError } from '@/api/types';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { mediaUrl } from '@/lib/config';

export function ProductImagesPanel({
  productId,
  images,
  canWrite,
}: {
  productId: string;
  images: ProductImage[];
  canWrite: boolean;
}) {
  const inputRef = useRef<HTMLInputElement>(null);
  const qc = useQueryClient();
  const [alt, setAlt] = useState('');

  const upload = useMutation({
    mutationFn: (file: File) => uploadProductImage(productId, file, alt.trim()),
    onSuccess: () => {
      setAlt('');
      if (inputRef.current) inputRef.current.value = '';
      void qc.invalidateQueries({ queryKey: ['dashboard', 'product', productId] });
    },
  });

  const err = upload.error instanceof ApiError ? upload.error.message : null;

  return (
    <Card className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div>
          <h3 className="font-semibold text-midnight">صور المنتج</h3>
          <p className="text-sm text-slate">تظهر للزبائن في التطبيق — JPEG أو PNG، حتى عدة صور.</p>
        </div>
        {canWrite ? (
          <Button type="button" disabled={upload.isPending} onClick={() => inputRef.current?.click()}>
            {upload.isPending ? 'جاري الرفع…' : '+ إضافة صورة'}
          </Button>
        ) : null}
      </div>

      {images.length === 0 ? (
        <div className="rounded-xl border border-dashed border-line bg-mist/40 px-4 py-10 text-center text-sm text-slate">
          لا صور بعد.
          {canWrite ? ' اضغط «إضافة صورة» لرفع أول صورة.' : null}
        </div>
      ) : (
        <ul className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4">
          {images.map((img) => (
            <li key={img.id} className="overflow-hidden rounded-xl border border-line bg-white shadow-sm">
              <img src={mediaUrl(img.image)} alt={img.alt || 'صورة المنتج'} className="aspect-[4/3] w-full object-cover" />
              {img.alt ? <p className="truncate px-2 py-1.5 text-xs text-slate">{img.alt}</p> : null}
            </li>
          ))}
        </ul>
      )}

      {canWrite ? (
        <div className="flex flex-col gap-2 border-t border-line pt-4 sm:flex-row sm:items-end">
          <label className="flex-1 space-y-1 text-sm">
            <span className="text-slate">وصف الصورة (اختياري)</span>
            <Input value={alt} onChange={(e) => setAlt(e.target.value)} placeholder="مثال: لقطة قريبة للطبق" />
          </label>
          <input
            ref={inputRef}
            type="file"
            accept="image/jpeg,image/png,image/webp,image/*"
            className="hidden"
            onChange={(e) => {
              const file = e.target.files?.[0];
              if (file) upload.mutate(file);
            }}
          />
        </div>
      ) : null}

      {err ? <p className="rounded-xl bg-red-50 px-3 py-2 text-sm text-red-800">{err}</p> : null}
    </Card>
  );
}