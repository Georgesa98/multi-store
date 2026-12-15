import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';

import { createPlatformStore } from '@/api/platform-stores';
import { ApiError } from '@/api/types';
import { Button } from '@/components/ui/button';
import { Card } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Textarea } from '@/components/ui/textarea';

export function StoreNewPage() {
  const navigate = useNavigate();
  const qc = useQueryClient();
  const [name, setName] = useState('');
  const [ownerEmail, setOwnerEmail] = useState('');
  const [ownerName, setOwnerName] = useState('');
  const [ownerPhone, setOwnerPhone] = useState('');
  const [phone, setPhone] = useState('');
  const [address, setAddress] = useState('');
  const [slug, setSlug] = useState('');
  const [code, setCode] = useState('');
  const [description, setDescription] = useState('');
  const [commission, setCommission] = useState('');

  const create = useMutation({
    mutationFn: () =>
      createPlatformStore({
        name: name.trim(),
        owner_email: ownerEmail.trim(),
        owner_full_name: ownerName.trim(),
        owner_phone: ownerPhone.trim() || undefined,
        phone: phone.trim() || undefined,
        address_text: address.trim() || undefined,
        slug: slug.trim() || undefined,
        code: code.trim() || undefined,
        description: description.trim() || undefined,
        commission_rate: commission.trim() || undefined,
      }),
    onSuccess: (store) => {
      void qc.invalidateQueries({ queryKey: ['platform', 'stores'] });
      navigate('/platform/stores', { state: { createdId: store.id } });
    },
  });

  const err = create.error instanceof ApiError ? create.error.message : null;

  return (
    <div className="space-y-5">
      <Link to="/platform/stores" className="text-sm font-medium text-cyan-ink hover:underline">
        ← المتاجر
      </Link>
      <div>
        <h2 className="text-2xl font-bold text-midnight">متجر جديد</h2>
        <p className="mt-1 text-sm text-slate">
          يُنشأ بحالة «بانتظار الاعتماد». يُعيَّن المالك كـ store_admin؛ الباكند يرسل دعوة بالبريد لضبط كلمة المرور (إذا البريد مضبوط على السيرفر).
        </p>
      </div>
      <Card className="max-w-xl space-y-4">
        <Field label="اسم المتجر *" value={name} onChange={setName} />
        <Field label="بريد المالك *" value={ownerEmail} onChange={setOwnerEmail} dir="ltr" />
        <Field label="اسم المالك *" value={ownerName} onChange={setOwnerName} />
        <Field label="هاتف المالك" value={ownerPhone} onChange={setOwnerPhone} dir="ltr" />
        <Field label="هاتف المتجر" value={phone} onChange={setPhone} dir="ltr" />
        <label className="block space-y-1 text-sm">
          <span className="font-medium text-midnight">العنوان</span>
          <Textarea value={address} onChange={(e) => setAddress(e.target.value)} rows={2} />
        </label>
        <Field label="الوصف" value={description} onChange={setDescription} />
        <OptionalFieldsRow slug={slug} setSlug={setSlug} code={code} setCode={setCode} commission={commission} setCommission={setCommission} />
        {err ? <p className="rounded-xl bg-red-50 px-3 py-2 text-sm text-red-800">{err}</p> : null}
        <Button type="button" disabled={!name.trim() || !ownerEmail.trim() || !ownerName.trim() || create.isPending} onClick={() => create.mutate()}>
          {create.isPending ? 'جاري الإنشاء…' : 'إنشاء المتجر'}
        </Button>
      </Card>
    </div>
  );
}

function Field({
  label,
  value,
  onChange,
  dir,
}: {
  label: string;
  value: string;
  onChange: (v: string) => void;
  dir?: 'ltr' | 'rtl';
}) {
  return (
    <label className="block space-y-1 text-sm">
      <span className="font-medium text-midnight">{label}</span>
      <Input value={value} onChange={(e) => onChange(e.target.value)} dir={dir} />
    </label>
  );
}

function OptionalFieldsRow({
  slug,
  setSlug,
  code,
  setCode,
  commission,
  setCommission,
}: {
  slug: string;
  setSlug: (v: string) => void;
  code: string;
  setCode: (v: string) => void;
  commission: string;
  setCommission: (v: string) => void;
}) {
  return (
    <div className="grid gap-3 sm:grid-cols-3">
      <Field label="Slug (اختياري)" value={slug} onChange={setSlug} dir="ltr" />
      <Field label="رمز الطلبات" value={code} onChange={setCode} dir="ltr" />
      <Field label="عمولة المنصة" value={commission} onChange={setCommission} dir="ltr" />
    </div>
  );
}