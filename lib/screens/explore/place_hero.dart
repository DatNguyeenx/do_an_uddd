import 'package:flutter/material.dart';

import '../../models/place.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/image_icon_button.dart';

/// Ảnh lớn đầu trang chi tiết, có dòng ghi nguồn ảnh. Phần nội dung bên dưới
/// đè lên mép ảnh bằng một dải bo góc (giả làm mép trên của sheet).
class PlaceHeroAppBar extends StatelessWidget {
  const PlaceHeroAppBar({
    super.key,
    required this.place,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  static const imageHeight = 300.0;

  final Place place;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final credit = creditText(place.imageCredit);
    final background = Theme.of(context).scaffoldBackgroundColor;
    return SliverAppBar(
      pinned: true,
      expandedHeight: imageHeight,
      automaticallyImplyLeading: false,
      backgroundColor: context.palette.surface,
      leadingWidth: AppSize.tapTarget + AppSpace.lg,
      leading: Center(
        child: ImageIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Quay lại',
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      actions: [
        FavoriteImageButton(
          isFavorite: isFavorite,
          onPressed: onToggleFavorite,
        ),
        const Gap(AppSpace.md),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            AppNetworkImage(place.imageUrl),
            if (credit != null)
              Positioned(
                left: AppSpace.md,
                right: AppSpace.md,
                bottom: AppRadius.sheet + AppSpace.sm,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _ImageCreditLabel(credit),
                ),
              ),
          ],
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(AppRadius.sheet),
        child: Container(
          height: AppRadius.sheet,
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppRadius.sheetTop,
          ),
        ),
      ),
    );
  }

  /// "Ảnh: Tác giả · CC BY-SA 4.0"; `null` khi ảnh không có thông tin nguồn.
  static String? creditText(ImageCredit? credit) {
    if (credit == null) return null;
    final parts = [
      credit.author,
      credit.license,
    ].map((e) => e.trim()).where((e) => e.isNotEmpty);
    if (parts.isEmpty) return null;
    return 'Ảnh: ${parts.join(' · ')}';
  }
}

class _ImageCreditLabel extends StatelessWidget {
  const _ImageCreditLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppPalette.imageOverlay,
      borderRadius: AppRadius.smAll,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: 2),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.labelSmall!.copyWith(color: AppPalette.onImage),
      ),
    ),
  );
}
