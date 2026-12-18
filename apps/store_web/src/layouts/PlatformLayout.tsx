import { ShellLayout } from './ShellLayout';

const nav = [
  { to: '/platform', label: 'نظرة عامة', end: true },
  { to: '/platform/stores', label: 'المتاجر' },
  { to: '/platform/companies', label: 'شركات التوصيل' },
  { to: '/platform/users', label: 'المستخدمون' },
  { to: '/platform/orders', label: 'الطلبات' },
  { to: '/platform/insights', label: 'التقارير' },
  { to: '/platform/ledger', label: 'دفتر المنصة' },
  { to: '/platform/payouts', label: 'المدفوعات' },
];

export function PlatformLayout() {
  return <ShellLayout title="إدارة المنصة" navItems={nav} />;
}