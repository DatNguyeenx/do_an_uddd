import 'package:flutter/material.dart';

import '../models/place.dart';
import '../theme/app_theme.dart';
import 'app_network_image.dart';
import 'image_icon_button.dart';
import 'meta_row.dart';
import 'rating_badge.dart';

/// Thẻ địa danh trong danh sách: ảnh 16:9, điểm, nút yêu thích, tên và thông tin phụ.
class PlaceCard extends StatelessWidget {
  const PlaceCard({
    super.key,
    required this.place,
    required this.onTap,
    this.isFavorite = false,
    this.onToggleFavorite,
    this.extraInfo,
  });

  final Place place;
  final VoidCallback onTap;
  final bool isFavorite;

  /// `null` thì ẩn nút yêu thích.
  final VoidCallback? onToggleFavorite;

  /// Thêm vào cuối dòng thông tin, vd. khoảng cách "2,4 km".
  final String? extraInfo;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppNetworkImage(place.imageUrl),
                Positioned(
                  top: AppSpace.md,
                  left: AppSpace.md,
                  child: RatingBadge(place.rating),
                ),
                if (onToggleFavorite != null)
                  Positioned(
                    top: AppSpace.sm,
                    right: AppSpace.sm,
                    child: FavoriteImageButton(
                      isFavorite: isFavorite,
                      onPressed: onToggleFavorite,
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: context.text.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const Gap(AppSpace.xs),
                MetaRow(
                  icon: Icons.location_on_outlined,
                  items: [
                    place.location,
                    place.category,
                    '${place.reviewCount} đánh giá',
                    ?extraInfo,
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
