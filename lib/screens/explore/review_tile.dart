import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/review.dart';
import '../../provider/place_provider.dart';
import '../../provider/profile_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/text_utils.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/review_photos.dart';
import '../../widgets/user_avatar.dart';

/// Một nhận xét; đánh giá của chính mình có thêm nút xoá.
class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final isMine =
        review.authorId != null &&
        review.authorId == context.read<ProfileProvider>().userId;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.md,
          AppSpace.md,
          AppSpace.xs,
          AppSpace.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                UserAvatar(name: review.author, size: 32),
                const Gap(AppSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMine ? '${review.author} (bạn)' : review.author,
                        style: text.labelLarge,
                      ),
                      Text(
                        formatDate(review.createdAt),
                        style: text.labelSmall!.copyWith(
                          color: palette.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                RatingStars(rating: review.stars.toDouble()),
                if (isMine)
                  IconButton(
                    tooltip: 'Xóa đánh giá của bạn',
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  )
                else
                  const Gap(AppSpace.sm),
              ],
            ),
            const Gap(AppSpace.sm),
            Padding(
              padding: const EdgeInsets.only(right: AppSpace.sm),
              child: Text(review.content, style: text.bodyLarge),
            ),
            if (review.photos.isNotEmpty) ...[
              const Gap(AppSpace.sm),
              ReviewPhotoStrip(review.photos, size: 64),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final places = context.read<PlaceProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Xóa đánh giá?'),
        content: const Text('Đánh giá của bạn sẽ bị xóa khỏi địa danh này.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok == true) places.removeReview(review.id);
  }
}
