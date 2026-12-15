# store_web — لوحة المتجر وإدارة المنصة

تطبيق ويب واحد (React + Vite + TypeScript) لـ:

- **صاحب المتجر / الفريق** → `/dashboard/*` — API: `/api/v1/dashboard/`
- **سوبر أدمن** → `/platform/*` — API: `/api/v1/platform/`

لا توجد واجهة لشركة التوصيل (`/api/v1/company/`).

العقد الرسمي: [`backend/schema.yml`](../../backend/schema.yml). مسارات الـ API تستخدم `apiPath()` (شرطة نهائية قبل `?`) ومطابقة لـ §9.3 و§9.6 في [`backend/AGENTS.md`](../../backend/AGENTS.md). حذف منتج/قسيمة/عقد توصيل في الواجهة = **أرشفة/إيقاف** عبر DELETE كما في العقد، وليس حذفاً فعلياً.

## المتطلبات

- Node.js 20+
- باكند يعمل على `http://127.0.0.1:8000` أو الإنتاج (راجع `.env`)

## الإعداد

```powershell
cd apps\store_web
Copy-Item .env.example .env
npm install
npm run api:generate   # يولّد src/api/schema.d.ts من العقد (اختياري)
npm run dev
```

التطوير على [http://localhost:5173](http://localhost:5173).

## متغيرات البيئة

| المتغير | الوصف |
|--------|--------|
| `VITE_API_BASE_URL` | أساس الـ API، مثال `http://127.0.0.1:8000/api/v1` |

## الشاشات

### لوحة المتجر (`/dashboard`)

| المسار | الوظيفة |
|--------|---------|
| `/dashboard` | نظرة عامة وإحصاءات الفترة |
| `/dashboard/orders` | قائمة الطلبات (بحث، فلتر، إجراءات) |
| `/dashboard/orders/:id` | تفاصيل الطلب وسجل الحالة |
| `/dashboard/products` | المنتجات (+ زر **منتج جديد**) |
| `/dashboard/products/new` | إنشاء منتج (اسم، سعر، مخزون، قسم) |
| `/dashboard/products/:id` | تحرير منتج، متغيرات، مخزون، صور، حذف |
| `/dashboard/categories` | التصنيفات |
| `/dashboard/coupons` | القسائم |
| `/dashboard/reviews` | التقييمات والرد |
| `/dashboard/deliveries` | مهام التوصيل |
| `/dashboard/insights` | تقارير المبيعات |
| `/dashboard/ledger` | دفتر الحساب |
| `/dashboard/settings` | إعدادات المتجر + **ساعات العمل** |
| `/dashboard/partners` | **شركاء التوصيل** (عقود، أولوية) |

التعديلات على الكتالوج والطلبات تتطلب دور `store_admin`؛ `store_staff` قراءة وانتقالات الطلبات حسب السياسة الحالية.

### إدارة المنصة (`/platform`)

| المسار | الوظيفة |
|--------|---------|
| `/platform` | نظرة عامة |
| `/platform/stores` | اعتماد / تعليق المتاجر |
| `/platform/stores/new` | **إنشاء متجر** + مالك جديد |
| `/platform/companies` | شركات التوصيل |
| `/platform/users` | المستخدمون (تفعيل / تعطيل) |
| `/platform/orders` | كل الطلبات |
| `/platform/insights` | تقارير المنصة |
| `/platform/ledger` | دفتر المنصة |
| `/platform/payouts` | دورات المدفوعات (تسوية / تأكيد دفع) |

## حسابات تجريبية (`seed_demo`)

| البريد | كلمة المرور | الواجهة |
|--------|-------------|---------|
| `owner@pizza.example` | `Demo12345!` | `/dashboard` |
| `admin@example.com` | `Demo12345!` | `/platform` |

`customer@example.com` يُوجَّه إلى `/forbidden`.

## الأوامر

| أمر | وظيفة |
|-----|--------|
| `npm run dev` | خادم التطوير |
| `npm run build` | بناء الإنتاج (`tsc` + Vite) |
| `npm run api:generate` | تحديث أنواع OpenAPI من `backend/schema.yml` |
| `npm run lint` | ESLint |

## الهوية البصرية

ألوان من تطبيق الزبون: midnight `#0B1F3A`, cyan `#00D4FF`, خط **IBM Plex Sans Arabic**, واجهة RTL.