import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/review_photos.dart';
import '../../widgets/section_header.dart';

/// Lưới 3 cột xem trước ảnh trong các đánh giá; ô cuối hiện "+n" nếu còn ảnh.
class VisitorPhotosSection extends StatelessWidget {
  const VisitorPhotosSection({super.key, required this.photos});

  static const title = 'Ảnh du khách';
  static const preview = 6;

  final List<String> photos;

  void _openAll(BuildContext context) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => VisitorPhotosPage(title: title, photos: photos),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final shown = photos.take(preview).toList();
    final more = photos.length - shown.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: title,
          actionLabel: 'Xem tất cả (${photos.length})',
          onAction: () => _openAll(context),
          padding: EdgeInsets.zero,
        ),
        const Gap(AppSpace.sm),
        LayoutBuilder(
          builder: (_, constraints) => Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (var i = 0; i < shown.length; i++)
                PhotoThumbnail(
                  url: shown[i],
                  size: (constraints.maxWidth - 2 * AppSpace.sm) / 3,
                  semanticLabel: 'Ảnh du khách ${i + 1}/${photos.length}',
                  onTap: i == shown.length - 1 && more > 0
                      ? () => _openAll(context)
                      : () => openPhotoViewer(context, photos, i),
                  overlay: i == shown.length - 1 && more > 0
                      ? ColoredBox(
                          color: AppPalette.imageOverlay,
                          child: Center(
                            child: Text(
                              '+$more',
                              style: context.text.titleMedium!.copyWith(
                                color: AppPalette.onImage,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        )
                      : null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
