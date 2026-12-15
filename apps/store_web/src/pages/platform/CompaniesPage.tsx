import { Link } from 'react-router-dom';

import { Card } from '@/components/ui/card';

export function CompaniesPage() {
  return (
    <div className="space-y-5">
      <h2 className="text-2xl font-bold text-midnight">شركات التوصيل</h2>

      <Card className="mx-auto max-w-lg py-14 text-center">
        <span className="inline-flex h-14 w-14 items-center justify-center rounded-2xl bg-cyan-soft text-lg font-bold text-midnight">
          …
        </span>
        <h3 className="mt-4 text-lg font-bold text-midnight">الخدمة قيد الإنشاء</h3>
        <p className="mx-auto mt-2 max-w-sm text-sm leading-relaxed text-slate">
          إدارة شركات التوصيل من لوحة المنصّة ستتوفر قريباً. حالياً يمكنك متابعة المتاجر
          والطلبات من الأقسام الأخرى.
        </p>
        <Link
          to="/platform"
          className="mt-8 inline-flex items-center justify-center rounded-xl bg-midnight px-5 py-2.5 text-sm font-semibold text-white hover:bg-midnight/90"
        >
          العودة للنظرة العامة
        </Link>
      </Card>
    </div>
  );
}