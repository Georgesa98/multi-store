import 'package:flutter/material.dart';

import 'shell_bottom_nav.dart';

/// هيكل موحّد: محتوى الصفحة + شريط تنقّل سفلي ثابت.
class ShellScaffold extends StatelessWidget {
  const ShellScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.pageBar,
    this.extendBody = false,
  });

  final Widget body;
  final PreferredSizeWidget? appBar;
  /// شريط إجراءات خاص بالصفحة (مثل «أضف للسلة») فوق الشريط السفلي.
  final Widget? pageBar;
  final bool extendBody;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: extendBody,
      appBar: appBar,
      body: body,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?pageBar,
          const ShellBottomNav(),
        ],
      ),
    );
  }
}