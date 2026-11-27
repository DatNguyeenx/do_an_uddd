import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Ba số liệu trên một hàng, ngăn bằng đường kẻ dọc.
class ProfileStats extends StatelessWidget {
  const ProfileStats({super.key, required this.items});

  /// Mỗi phần tử là (số, nhãn).
  final List<(int, String)> items;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Card(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              if (i > 0) const VerticalDivider(width: 1),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.xs,
                    vertical: AppSpace.md,
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${items[i].$1}',
                        style: text.titleMedium!.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(
                        items[i].$2,
                        textAlign: TextAlign.center,
                        style: text.labelSmall!.copyWith(
                          color: context.palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
