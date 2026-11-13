import 'package:customer_app/app/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('شاشة البداية تعرض اسم التطبيق', (tester) async {
    await tester.pumpWidget(const CustomerApp());
    expect(find.text('متعدد المتاجر'), findsOneWidget);
  });
}
