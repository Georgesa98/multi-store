import 'package:customer_app/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// زر الإرسال يستبدل نصه بمؤشر تحميل صغير. إن ضُغط المؤشر رأسياً (كما ظهر
/// على المحاكي) صار شرطة أفقية بدل حلقة، فتختبر هذه الحالة قياسه الفعلي.
void main() {
  testWidgets('مؤشر التحميل داخل الزر يبقى مربعاً 22×22', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: null,
              child: const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
        ),
      ),
    );

    final size = tester.getSize(find.byType(CircularProgressIndicator));
    expect(size, const Size(22, 22));
  });
}
