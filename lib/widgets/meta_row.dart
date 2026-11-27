import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Dòng thông tin phụ "Quảng Ninh · Biển · 130 đánh giá", tự xuống dòng khi chữ to.
class MetaRow extends StatelessWidget {
  const MetaRow({super.key, required this.items, this.icon, this.color});

  final List<String> items;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = context.text.bodySmall!.copyWith(
      color: color ?? palette.textSecondary,
    );
    final parts = items.where((e) => e.isNotEmpty).join('  ·  ');
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          if (icon != null) ...[
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(icon, size: 16, color: color ?? palette.textMuted),
            ),
            const TextSpan(text: ' '),
          ],
          TextSpan(text: parts),
        ],
      ),
    );
  }
}
