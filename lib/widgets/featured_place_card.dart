import 'package:flutter/material.dart';

import '../models/place.dart';
import '../theme/app_theme.dart';
import 'app_network_image.dart';
import 'image_icon_button.dart';
import 'rating_badge.dart';

/// Thẻ ảnh lớn cho mục "Nổi bật" cuộn ngang; tên in trên lớp mờ dưới ảnh.
class FeaturedPlaceCard extends StatelessWidget {
  const FeaturedPlaceCard({
    super.key,
    required this.place,
    required this.onTap,
    this.isFavorite = false,
    this.onToggleFavorite,
    this.width = 250,
  });

  final Place place;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;
  final double width;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: 5 / 6,
        child: Card(
          elevation: 1,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg + 4)),
          ),
          child: InkWell(
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppNetworkImage(place.imageUrl),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: AppPalette.imageScrim,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.md,
                        AppSpace.xxl,
                        AppSpace.md,
                        AppSpace.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            place.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium!.copyWith(
                              color: AppPalette.onImage,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            [
                              place.location,
                              place.category,
                            ].where((e) => e.isNotEmpty).join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall!.copyWith(
                              color: AppPalette.onImage,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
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
        ),
      ),
    );
  }
}
