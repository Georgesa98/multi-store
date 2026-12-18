import { NavLink, Outlet } from 'react-router-dom';

import { useAuth } from '@/auth/AuthProvider';
import { Button } from '@/components/ui/button';
import { cn } from '@/lib/utils';

export function ShellLayout({
  title,
  navItems,
}: {
  title: string;
  navItems: { to: string; label: string; end?: boolean }[];
}) {
  const { user, logout } = useAuth();

  return (
    <div className="flex min-h-screen">
      <aside className="flex w-64 shrink-0 flex-col border-l border-line bg-white">
        <div className="border-b border-line px-5 py-5">
          <p className="text-xs font-medium text-cyan-ink">متعدد المتاجر</p>
          <h1 className="text-lg font-bold text-midnight">{title}</h1>
        </div>
        <nav className="flex flex-1 flex-col gap-1 overflow-y-auto p-3">
          {navItems.map((item) => (
            <NavLink
              key={item.to}
              to={item.to}
              end={item.end}
              className={({ isActive }) =>
                cn(
                  'rounded-xl px-3 py-2.5 text-sm font-medium transition',
                  isActive
                    ? 'bg-cyan-soft text-midnight'
                    : 'text-slate hover:bg-mist hover:text-midnight',
                )
              }
            >
              {item.label}
            </NavLink>
          ))}
        </nav>
        <div className="border-t border-line p-4">
          <p className="truncate text-sm font-medium text-midnight">
            {user?.full_name || user?.email}
          </p>
          <p className="truncate text-xs text-slate">{user?.email}</p>
          <Button
            type="button"
            variant="ghost"
            className="mt-3 w-full"
            onClick={() => void logout()}
          >
            تسجيل الخروج
          </Button>
        </div>
      </aside>
      <main className="min-w-0 flex-1 p-6 lg:p-8">
        <Outlet />
      </main>
    </div>
  );
}