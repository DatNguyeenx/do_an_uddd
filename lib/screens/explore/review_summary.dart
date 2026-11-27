import 'package:flutter/material.dart';

import '../../models/review.dart';
import '../../theme/app_theme.dart';
import '../../widgets/rating_stars.dart';

/// Điểm tổng (số lớn, sao, số đánh giá) và thanh phân bố 5 → 1 sao.
///
/// [rating], [reviewCount] gồm cả số liệu có sẵn của dữ liệu mẫu; thanh phân
/// bố chỉ tính được từ [reviews] gửi trong app nên ẩn khi chưa có đánh giá nào.
class ReviewSummary extends StatelessWidget {
  const ReviewSummary({
    super.key,
    required this.rating,
    required this.reviewCount,
    required this.reviews,
  });

  final double rating;
  final int reviewCount;
  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final counts = List.filled(5, 0);
    for (final r in reviews) {
      if (r.stars >= 1 && r.stars <= 5) counts[r.stars - 1]++;
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Row(
          children: [
            Flexible(
              child: Column(
                children: [
                  Text(rating.toStringAsFixed(1), style: text.displaySmall),
                  RatingStars(rating: rating),
                  const Gap(AppSpace.xs),
                  Text(
                    '$reviewCount đánh giá',
                    textAlign: TextAlign.center,
                    style: text.labelSmall!.copyWith(
                      color: context.palette.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (reviews.isNotEmpty) ...[
              const Gap(AppSpace.lg),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    for (var stars = 5; stars >= 1; stars--)
                      _StarBar(
                        stars: stars,
                        count: counts[stars - 1],
                        total: reviews.length,
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StarBar extends StatelessWidget {
  const _StarBar({
    required this.stars,
    required this.count,
    required this.total,
  });

  final int stars;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      label: '$stars sao: $count đánh giá',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              // Cố định bề rộng số để 5 thanh bắt đầu thẳng hàng ("1" hẹp hơn "5").
              SizedBox(
                width: MediaQuery.textScalerOf(context).scale(AppSpace.sm),
                child: Text(
                  '$stars',
                  textAlign: TextAlign.center,
                  style: context.text.labelSmall!.copyWith(
                    color: palette.textMuted,
                  ),
                ),
              ),
              const Gap(AppSpace.sm),
              Expanded(
                child: ClipRRect(
                  borderRadius: AppRadius.smAll,
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : count / total,
                    minHeight: 6,
                    color: palette.star,
                    backgroundColor: palette.surfaceMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
