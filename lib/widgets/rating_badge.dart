import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Nhãn điểm đánh giá nổi trên ảnh: sao vàng và số điểm.
class RatingBadge extends StatelessWidget {
  const RatingBadge(this.rating, {super.key});

  final double rating;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '${rating.toStringAsFixed(1)} sao',
    child: ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.sm - 2,
          AppSpace.xs,
          AppSpace.sm,
          AppSpace.xs,
        ),
        decoration: const ShapeDecoration(
          color: AppPalette.onImageSurface,
          shape: StadiumBorder(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star_rounded, size: 17, color: context.palette.star),
            const Gap(2),
            Text(
              rating.toStringAsFixed(1),
              style: context.text.labelLarge!.copyWith(
                fontWeight: FontWeight.w700,
                color: AppPalette.onImageSurfaceText,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
