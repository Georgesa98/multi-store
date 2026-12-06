import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state.dart';

/// شاشة مؤقتة لتبويب لم يُبنَ بعد. تُستبدل في الشريحة التالية.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({
    super.key,
    required this.title,
    required this.icon,
    required this.message,
  });

  final String title;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyState(icon: icon, title: 'قريباً', message: message),
    );
  }
}
