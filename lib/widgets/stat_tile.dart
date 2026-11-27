import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Ô số liệu: nhãn và icon ở trên, số lớn, chú thích nhỏ (vd. "+3 tuần này").
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.caption,
    this.captionPositive = false,
  });

  final String label;
  final String value;
  final IconData? icon;
  final String? caption;

  /// Chú thích là tin tốt thì tô màu success.
  final bool captionPositive;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final iconData = icon;
    final note = caption;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: AppSpace.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: text.bodySmall!.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (iconData != null)
                  Icon(iconData, size: 20, color: palette.primary),
              ],
            ),
            Text(
              value,
              style: text.displaySmall!.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (note != null)
              Text(
                note,
                style: text.labelSmall!.copyWith(
                  color: captionPositive ? palette.success : palette.textMuted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
