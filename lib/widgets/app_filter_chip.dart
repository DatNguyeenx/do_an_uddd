import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Chip lọc chung cho Khám phá, Bài viết, Cộng đồng, Admin: chọn thì nền primaryContainer.
class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.onDeleted,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final IconData? icon;

  /// Hiện nút x để bỏ lọc, vd. chip tỉnh đang chọn.
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final foreground = selected
        ? palette.onPrimaryContainer
        : palette.textPrimary;
    final iconData = icon;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: onSelected,
      labelStyle: context.text.labelLarge!.copyWith(
        color: foreground,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
      avatar: iconData == null
          ? null
          : Icon(iconData, size: 18, color: foreground),
      onDeleted: onDeleted,
      deleteIcon: const Icon(Icons.close_rounded, size: 16),
      deleteIconColor: foreground,
      deleteButtonTooltipMessage: 'Bỏ lọc $label',
    );
  }
}
