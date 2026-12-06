import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// شريط حالة وشريط تنقّل شفافان بأيقونات غامقة، لأن خلفية كل الشاشات بيضاء.
///
/// الشفافية تكشف خلفية الصفحة نفسها، فلا يظهر لون ثالث لا وجود له في الهوية.
/// يُستخدم في `main.dart` قبل أول إطار، ويُعاد الإعلان عنه بـ
/// `AnnotatedRegion` في جذر التطبيق.
const lightSystemUi = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.dark, // أندرويد
  statusBarBrightness: Brightness.light, // iOS
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarIconBrightness: Brightness.dark,
  systemNavigationBarDividerColor: Colors.transparent,
);
