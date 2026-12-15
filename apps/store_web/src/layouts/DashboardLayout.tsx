import { ShellLayout } from './ShellLayout';

const nav = [
  { to: '/dashboard', label: 'نظرة عامة', end: true },
  { to: '/dashboard/orders', label: 'الطلبات' },
  { to: '/dashboard/products', label: 'المنتجات' },
  { to: '/dashboard/categories', label: 'التصنيفات' },
  { to: '/dashboard/coupons', label: 'القسائم' },
  { to: '/dashboard/reviews', label: 'التقييمات' },
  { to: '/dashboard/deliveries', label: 'التوصيل' },
  { to: '/dashboard/partners', label: 'شركاء التوصيل' },
  { to: '/dashboard/insights', label: 'التقارير' },
  { to: '/dashboard/ledger', label: 'دفتر الحساب' },
  { to: '/dashboard/settings', label: 'إعدادات المتجر' },
];

export function DashboardLayout() {
  return <ShellLayout title="لوحة المتجر" navItems={nav} />;
}