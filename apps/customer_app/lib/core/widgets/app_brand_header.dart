import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// ترويسة الهوية المستخدمة في شاشات الدخول والتسجيل.
class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({
    super.key,
    this.title = 'متعدد المتاجر',
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      children: [
        Container(
          height: 72,
          width: 72,
          decoration: BoxDecoration(
            color: AppColors.midnight,
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Icon(
            Icons.storefront_outlined,
            size: 38,
            color: AppColors.cyan,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
