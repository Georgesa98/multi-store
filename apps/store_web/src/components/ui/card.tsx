import type { HTMLAttributes, ReactNode } from 'react';

import { cn } from '@/lib/utils';

export function Card({
  className,
  children,
  ...props
}: HTMLAttributes<HTMLDivElement> & { children: ReactNode }) {
  return (
    <div
      className={cn(
        'rounded-2xl border border-line bg-white p-6 shadow-sm shadow-midnight/5',
        className,
      )}
      {...props}
    >
      {children}
    </div>
  );
}