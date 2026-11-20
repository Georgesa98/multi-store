import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../models/product_category.dart';

/// شريط أقسام أفقي: «الكل» ثم أقسام المتجر.
///
/// الترشيح على الخادم، فهذه الأزرار تغيّر الطلب لا القائمة المعروضة فقط.
class CategoryStrip extends StatelessWidget {
  const CategoryStrip({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  final List<ProductCategory> categories;

  /// الـ slug المختار، أو `''` لـ«الكل».
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        children: [
          _Chip(
            label: 'الكل',
            selected: selected.isEmpty,
            onTap: () => onSelect(''),
          ),
          for (final category in categories) ...[
            const SizedBox(width: 8),
            _Chip(
              label: category.name,
              selected: selected == category.slug,
              onTap: () => onSelect(category.slug),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      // السماوي خلفيةً والنص كحلي: لون الإشارة لا يحمل نصاً أبيض.
      selectedColor: AppColors.cyan,
      backgroundColor: scheme.surface,
      side: BorderSide(
        color: selected ? AppColors.cyan : scheme.outlineVariant,
      ),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? AppColors.midnight : scheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}
