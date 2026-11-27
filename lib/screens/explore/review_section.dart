import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/place.dart';
import '../../provider/place_provider.dart';
import '../../provider/profile_provider.dart';
import '../../services/session_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';
import 'review_sheet.dart';
import 'review_summary.dart';
import 'review_tile.dart';

/// Mục "Đánh giá": điểm tổng, nút viết/sửa và danh sách nhận xét.
class ReviewSection extends StatelessWidget {
  const ReviewSection({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final places = context.watch<PlaceProvider>();
    final reviews = places.reviewsFor(place.id);
    final rating = places.ratingOf(place);
    final reviewCount = places.reviewCountOf(place);
    final userId = context.watch<ProfileProvider>().userId;
    final myReview = userId == null
        ? null
        : places.reviewBy(placeId: place.id, authorId: userId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Đánh giá', padding: EdgeInsets.zero),
        const Gap(AppSpace.sm),
        if (rating > 0 || reviewCount > 0) ...[
          ReviewSummary(
            rating: rating,
            reviewCount: reviewCount,
            reviews: reviews,
          ),
          const Gap(AppSpace.md),
        ],
        // Mỗi người chỉ có một đánh giá cho mỗi địa danh.
        if (myReview == null)
          AppButton.outlined(
            label: 'Viết đánh giá',
            icon: Icons.rate_review_outlined,
            expand: true,
            onPressed: () {
              if (SessionService.requireLogin(
                context,
                action: 'viết đánh giá',
              )) {
                showReviewSheet(context, place);
              }
            },
          )
        else if (!myReview.isHidden)
          AppButton.outlined(
            label: 'Sửa đánh giá',
            icon: Icons.edit_outlined,
            expand: true,
            onPressed: () =>
                showReviewSheet(context, place, existing: myReview),
          )
        else
          Text(
            'Đánh giá của bạn đã bị quản trị viên ẩn.',
            style: context.text.bodySmall!.copyWith(
              color: context.palette.textSecondary,
            ),
          ),
        const Gap(AppSpace.md),
        if (reviews.isEmpty)
          const EmptyState(
            icon: Icons.forum_outlined,
            title: 'Chưa có nhận xét',
            message: 'Bạn đã đến đây? Kể lại cho người đi sau.',
          )
        else
          for (final review in reviews) ...[
            ReviewTile(review: review),
            const Gap(AppSpace.sm),
          ],
      ],
    );
  }
}
