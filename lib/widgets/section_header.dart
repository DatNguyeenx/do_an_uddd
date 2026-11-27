import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Tiêu đề mục kèm nút "Xem tất cả" hoặc chú thích bên phải.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.caption,
    this.padding = AppSpace.screen,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Chữ mờ bên phải khi không có nút, vd. "15 địa danh".
  final String? caption;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final label = actionLabel;
    final note = caption;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.text.titleMedium),
            ),
          ),
          if (label != null && onAction != null)
            Flexible(
              child: TextButton(
                onPressed: onAction,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
          else if (note != null)
            Flexible(
              child: Text(
                note,
                textAlign: TextAlign.end,
                style: context.text.labelSmall!.copyWith(
                  color: context.palette.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
