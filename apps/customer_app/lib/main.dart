import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/app.dart';
import 'app/theme/system_ui_style.dart';

/// الواجهة تملأ الشاشة حتى تحت شريطي الحالة والتنقّل (edge-to-edge).
///
/// هذا ليس ترفاً: `targetSdk` 36، وأندرويد 15+ يفرض هذا النمط ولا يقبل تلوين
/// الشريطين. بدونه تظهر حزمة رمادية أعلى الشاشة وشريط أسود أسفلها. تفرضه هنا
/// صراحةً حتى تتصرّف النسخة نفسها بالشكل ذاته على كل إصدارات أندرويد.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(lightSystemUi);
  runApp(const CustomerApp());
}
