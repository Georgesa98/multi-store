import type { TextareaHTMLAttributes } from 'react';

import { cn } from '@/lib/utils';

export function Textarea({
  className,
  ...props
}: TextareaHTMLAttributes<HTMLTextAreaElement>) {
  return (
    <textarea
      className={cn(
        'min-h-[88px] w-full rounded-xl border border-line bg-white px-3 py-2.5 text-sm outline-none transition placeholder:text-slate/70 focus:border-cyan-ink focus:ring-2 focus:ring-cyan/30',
        className,
      )}
      {...props}
    />
  );
}