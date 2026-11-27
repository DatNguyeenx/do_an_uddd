import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';

/// Khung "chưa có gì": icon tròn, tiêu đề, một câu hướng dẫn và nút hành động tuỳ chọn.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final note = message;
    final label = actionLabel;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: palette.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: palette.primaryContainer,
              child: Icon(icon, size: 28, color: palette.onPrimaryContainer),
            ),
            const Gap(AppSpace.sm),
            Text(title, style: text.titleSmall, textAlign: TextAlign.center),
            if (note != null) ...[
              const Gap(AppSpace.xs),
              Text(note, style: text.bodySmall, textAlign: TextAlign.center),
            ],
            if (label != null && onAction != null) ...[
              const Gap(AppSpace.md),
              AppButton.tonal(label: label, onPressed: onAction, small: true),
            ],
          ],
        ),
      ),
    );
  }
}
