import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/loading_skeleton.dart';

/// Hàng giữ chỗ cho một `PostTile` khi bài cẩm nang đang tải.
class PostTileSkeleton extends StatelessWidget {
  const PostTileSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Đang tải',
    child: const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 64, height: 12),
                Gap(AppSpace.sm),
                SkeletonBox(width: double.infinity, height: 16),
                Gap(AppSpace.xs),
                SkeletonBox(width: 160, height: 16),
                Gap(AppSpace.sm),
                SkeletonBox(width: 120, height: 12),
              ],
            ),
          ),
          Gap(AppSpace.md),
          SkeletonBox(width: 92, height: 92, borderRadius: AppRadius.mdAll),
        ],
      ),
    ),
  );
}

/// Thẻ giữ chỗ cho một `CommunityPostCard` khi bài cộng đồng đang tải.
class CommunityPostSkeleton extends StatelessWidget {
  const CommunityPostSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Đang tải',
    child: const Card(
      child: Padding(
        padding: EdgeInsets.all(AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SkeletonBox(
                  width: 40,
                  height: 40,
                  borderRadius: AppRadius.lgAll,
                ),
                Gap(AppSpace.md),
                SkeletonBox(width: 120, height: 14),
              ],
            ),
            Gap(AppSpace.md),
            SkeletonBox(width: 200, height: 16),
            Gap(AppSpace.sm),
            SkeletonBox(width: double.infinity, height: 12),
            Gap(AppSpace.xs),
            SkeletonBox(width: double.infinity, height: 12),
          ],
        ),
      ),
    ),
  );
}
