# customer_app — تطبيق العميل

تطبيق Flutter لعميل منصّة «متعدد المتاجر»: يتصفّح المتاجر، يملأ سلالاً من عدة
متاجر، ويدفع للجميع بخطوة واحدة (الدفع عند الاستلام).

الواجهة عربية بالكامل (`ar`, RTL)، والثيم Material 3، وإدارة الحالة GetX.

## التشغيل

```powershell
cd apps\customer_app
flutter pub get

# الخادم المنشور (الافتراضي)
flutter run

# خادم آخر، بلا تعديل كود
flutter run --dart-define=API_BASE_URL=https://api.example.com/api/v1/

# محاكي Android على نفس الجهاز
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1/
```

`API_BASE_URL` يجب أن ينتهي بـ `/api/v1/`. إذا كان `http` (لا `https`)،
فالأندرويد يمنع الاتصال إلا بعد السماح بـ cleartext.

### بناء ملف APK للتجربة

```powershell
flutter build apk --release --dart-define=API_BASE_URL=https://api.example.com/api/v1/
# build\app\outputs\flutter-apk\app-release.apk
```

البناء الحالي موقّع بمفتاح debug — صالح للتجربة والتوزيع الداخلي، وليس للنشر
على Google Play.

### ملاحظة بناء: إصدار AndroidX مثبَّت

`flutter_secure_storage 11.2.0` يسحب `com.google.crypto.tink:tink-android:1.23.0`،
وهذا الـ POM يثبّت `androidx.annotation:annotation-jvm` على **1.8.2** — إصدار لم
يُنشر قط (السلسلة تنتقل من 1.8.1 إلى 1.9.0)، فيفشل البناء عند حل اعتماديات
الإضافة. `android/build.gradle.kts` يفرض `annotation-jvm:1.9.1` على كل
المشاريع الفرعية. الحل مؤقت، ويُزال عندما يصدر إصدار من tink بلا هذا الخطأ.

## علاقة التطبيق بالباك اند

- **لا يعدّل هذا المشروع شيئاً في `backend/`.** العقد هو `backend/schema.yml`،
  وهذا المشروع يستهلكه فقط.
- لا تستعمل Flutter web مع هذا الباك اند كما هو: `CORS_ALLOWED_ORIGINS`
  مضبوط على أصل لوحة React (`http://localhost:5173`). الموبايل وسطح المكتب
  لا يحتاجان CORS.
- الأخطاء تُقرأ من `code` الثابت، لا من نص الرسالة. الخريطة في
  `lib/core/api/error_messages.dart`.

## البنية

```
lib/
  app/          التطبيق، الثيم، المسارات، الربط الأولي
  core/
    api/        عميل Dio، تجديد التوكن، الأخطاء، الترقيم
    constants/  عناوين الخدمة ومسارات الـ API
    utils/      المال، التحقق، قراءة JSON
    widgets/    عناصر مشتركة (شعار، حقول، حالات فراغ/خطأ)
  features/
    splash/     تقرير البداية: جلسة صالحة أم شاشة دخول
    auth/       التسجيل والدخول والجلسة
    shell/      التبويبات الأربعة
    stores/     قائمة المتاجر وتفاصيل المتجر
    account/    حساب المستخدم
```

كل feature تتبع نفس الطبقية: `models` → `repositories` → `controllers` → `views`
مع `bindings` لتسجيل الاعتماديات.

## الحالة

مبني:

- تسجيل الدخول وإنشاء حساب، مع تجديد التوكن تلقائياً وإخراج آمن عند انتهائه.
- شاشة بداية تقرأ الجلسة المحفوظة.
- تصفّح المتاجر: بحث مؤجّل، سحب للتحديث، صفحات لا نهائية، حالات فراغ وخطأ.
- تفاصيل المتجر: ساعات العمل، الهاتف، شركات التوصيل.
- تبويب الحساب مع تسجيل الخروج.

التالي: الأقسام والمنتجات، السلة متعددة المتاجر، الدفع، الطلبات، التتبّع.

## الاختبارات

```powershell
flutter test
flutter analyze
```
