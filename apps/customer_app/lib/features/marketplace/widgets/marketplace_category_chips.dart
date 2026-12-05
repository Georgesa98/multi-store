import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../models/marketplace_category.dart';

/// أقسام السوق — الخادم يتوقع **اسم** القسم في `category=` لا الـ slug.
class MarketplaceCategoryChips extends StatelessWidget {
  const MarketplaceCategoryChips({
    super.key,
    required this.categories,
    required this.selectedName,
    required this.onSelect,
  });

  final List<MarketplaceCategory> categories;
  final String selectedName;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        children: [
          _Chip(
            label: 'الكل',
            selected: selectedName.isEmpty,
            onTap: () => onSelect(''),
          ),
          for (final category in categories) ...[
            const SizedBox(width: 8),
            _Chip(
              label: category.name,
              selected: selectedName == category.name,
              onTap: () => onSelect(category.name),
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