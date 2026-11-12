import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Hiển thị điểm 0–5 bằng 5 ngôi sao (hỗ trợ nửa sao).
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 16});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '${rating.toStringAsFixed(1)} trên 5 sao',
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 1; i <= 5; i++)
                Icon(
                  rating >= i
                      ? Icons.star_rounded
                      : rating >= i - 0.5
                          ? Icons.star_half_rounded
                          : Icons.star_outline_rounded,
                  size: size,
                  color: AppColors.star,
                ),
            ],
          ),
        ),
      );
}
