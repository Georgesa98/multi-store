import type { SelectHTMLAttributes } from 'react';

import { cn } from '@/lib/utils';

export function Select({ className, children, ...props }: SelectHTMLAttributes<HTMLSelectElement>) {
  return (
    <select
      className={cn(
        'rounded-xl border border-line bg-white px-3 py-2.5 text-sm outline-none focus:border-cyan-ink focus:ring-2 focus:ring-cyan/30',
        className,
      )}
      {...props}
    >
      {children}
    </select>
  );
}