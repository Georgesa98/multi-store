import 'package:flutter/material.dart';

/// غلاف لتبويب داخل [PageView]: يملأ الصفحة ويمنح الـ Scaffold قيوداً صحيحة.
class ShellTabPage extends StatelessWidget {
  const ShellTabPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(child: child);
  }
}