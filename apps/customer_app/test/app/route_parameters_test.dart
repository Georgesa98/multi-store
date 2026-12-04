import 'package:customer_app/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// وسائط المسار هي الطريقة التي تنتقل بها `slug` والاسم والعملة بين الشاشات،
/// وسوء توقيت فيها يعني طلباً إلى `stores//` أو عنواناً مشفّراً.
///
/// الاختبار يثبت أمرين: الـ binding يرى الوسائط وقت إنشائه، والنص العربي
/// يعود كما أُرسل لا كنسبة مئوية.
class _CaptureBinding extends Bindings {
  _CaptureBinding(this.into);

  final Map<String, String?> into;

  @override
  void dependencies() {
    into
      ..clear()
      ..addAll(Get.parameters);
  }
}

void main() {
  tearDown(Get.reset);

  test('مسارات التنقّل تضمّن الـ slug في العنوان وليس القالب', () {
    expect(
      AppRoutes.storeDetailOf('pizza-place'),
      '/stores/pizza-place',
    );
    expect(
      AppRoutes.catalogOf('pizza-place'),
      '/stores/pizza-place/catalog',
    );
    expect(
      AppRoutes.productDetailOf('pizza-place', 'margherita'),
      '/stores/pizza-place/products/margherita',
    );
  });

  testWidgets('storeDetailOf يمرّر slug من المسار وليس من القالب', (tester) async {
    final captured = <String, String?>{};

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: '/',
        getPages: [
          GetPage(name: '/', page: () => const SizedBox.shrink()),
          GetPage(
            name: '/stores/:slug',
            page: () => const SizedBox.shrink(),
            binding: _CaptureBinding(captured),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    Get.toNamed(AppRoutes.storeDetailOf('pizza-place'));
    await tester.pumpAndSettle();

    expect(captured['slug'], 'pizza-place');
  });

  testWidgets('القالب مع وسيط slug لا يكفي للتنقّل', (tester) async {
    final captured = <String, String?>{};

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: '/',
        getPages: [
          GetPage(name: '/', page: () => const SizedBox.shrink()),
          GetPage(
            name: '/stores/:slug',
            page: () => const SizedBox.shrink(),
            binding: _CaptureBinding(captured),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    Get.toNamed(
      '/stores/:slug',
      parameters: {'slug': 'pizza-place'},
    );
    await tester.pumpAndSettle();

    expect(captured['slug'], isNot('pizza-place'));
  });

  testWidgets('الـ binding يقرأ الوسائط وقت الإنشاء', (tester) async {
    final captured = <String, String?>{};

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: '/',
        getPages: [
          GetPage(name: '/', page: () => const SizedBox.shrink()),
          GetPage(
            name: '/stores/:slug',
            page: () => const SizedBox.shrink(),
            binding: _CaptureBinding(captured),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    Get.toNamed(AppRoutes.storeDetailOf('pizza-place'));
    await tester.pumpAndSettle();

    expect(captured['slug'], 'pizza-place');
  });

  testWidgets('الاسم العربي يعود كما أُرسل بلا تشفير', (tester) async {
    const name = 'مطعم البيتزا';
    final captured = <String, String?>{};

    await tester.pumpWidget(
      GetMaterialApp(
        initialRoute: '/',
        getPages: [
          GetPage(name: '/', page: () => const SizedBox.shrink()),
          GetPage(
            name: '/stores/:slug/catalog',
            page: () => const SizedBox.shrink(),
            binding: _CaptureBinding(captured),
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    Get.toNamed(
      AppRoutes.catalogOf('pizza-place'),
      parameters: {'name': name, 'currency': 'SYP'},
    );
    await tester.pumpAndSettle();

    expect(captured['name'], name);
    expect(captured['name'], isNot(contains('%')));
    expect(captured['currency'], 'SYP');
  });
}
