import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show LatLng;

import '../../models/place.dart';
import '../../theme/app_theme.dart';
import '../../utils/distance.dart';
import '../../widgets/app_button.dart';
import '../../widgets/meta_row.dart';
import '../checkin_page.dart';
import '../map_screen.dart';

/// Tên, địa chỉ, loại hình, điểm và khoảng cách (khi đã biết vị trí).
class PlaceTitleBlock extends StatelessWidget {
  const PlaceTitleBlock({
    super.key,
    required this.place,
    required this.rating,
    required this.reviewCount,
    this.distanceKm,
  });

  final Place place;
  final double rating;
  final int reviewCount;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final km = distanceKm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(place.name, style: text.headlineSmall),
        const Gap(AppSpace.sm),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MetaRow(icon: Icons.location_on_outlined, items: [place.address]),
            if (place.category.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: palette.primaryContainer,
                  borderRadius: AppRadius.smAll,
                ),
                child: Text(
                  place.category,
                  style: text.labelSmall!.copyWith(
                    color: palette.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const Gap(AppSpace.xs),
        Text.rich(
          TextSpan(
            style: text.bodySmall!.copyWith(color: palette.textSecondary),
            children: rating == 0
                ? const [TextSpan(text: 'Chưa có đánh giá')]
                : [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: palette.star,
                      ),
                    ),
                    TextSpan(
                      text: ' ${rating.toStringAsFixed(1)}',
                      style: text.labelLarge!.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    TextSpan(text: '  ·  $reviewCount đánh giá'),
                  ],
          ),
        ),
        if (km != null) ...[
          const Gap(AppSpace.xs),
          Row(
            children: [
              Icon(Icons.near_me_rounded, size: 16, color: palette.primary),
              const Gap(AppSpace.xs),
              Flexible(
                child: Text(
                  'Cách bạn ${formatDistance(km)}',
                  style: text.bodySmall!.copyWith(
                    color: palette.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Hai việc chính ở địa danh: chỉ đường và check-in, hai nút to cùng cỡ.
class PlacePrimaryActions extends StatelessWidget {
  const PlacePrimaryActions({
    super.key,
    required this.place,
    required this.hasCheckedIn,
  });

  final Place place;
  final bool hasCheckedIn;

  @override
  Widget build(BuildContext context) {
    final directions = AppButton(
      label: place.hasCoordinates ? 'Chỉ đường' : 'Chưa có toạ độ',
      icon: Icons.directions_rounded,
      expand: true,
      onPressed: place.hasCoordinates
          ? () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MapScreen(
                  destination: LatLng(place.lat!, place.lng!),
                  destinationName: place.name,
                ),
              ),
            )
          : null,
    );
    final checkIn = AppButton.tonal(
      label: hasCheckedIn ? 'Check-in lại' : 'Check-in',
      icon: hasCheckedIn
          ? Icons.check_circle_outline_rounded
          : Icons.add_location_alt_outlined,
      expand: true,
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CheckInPage(initialPlace: place)),
      ),
    );
    // Chữ to thì hai nút cạnh nhau phải xuống dòng nhãn; xếp chồng dễ đọc hơn.
    if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Column(children: [directions, const Gap(AppSpace.sm), checkIn]);
    }
    return Row(
      children: [
        Expanded(child: directions),
        const Gap(AppSpace.md),
        Expanded(child: checkIn),
      ],
    );
  }
}

/// Mục "Giới thiệu"; mô tả dài thì thu gọn, bấm "Xem thêm" để mở hết.
class PlaceAboutSection extends StatefulWidget {
  const PlaceAboutSection({super.key, required this.description});

  static const collapsedLines = 5;

  /// Ngắn hơn mức này thì 5 dòng đã đủ chứa, không cần nút "Xem thêm".
  static const collapseFromLength = 260;

  final String description;

  @override
  State<PlaceAboutSection> createState() => _PlaceAboutSectionState();
}

class _PlaceAboutSectionState extends State<PlaceAboutSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final collapsible =
        widget.description.length > PlaceAboutSection.collapseFromLength;
    final collapsed = collapsible && !_expanded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text('Giới thiệu', style: text.titleMedium),
        ),
        const Gap(AppSpace.sm),
        Text(
          widget.description,
          maxLines: collapsed ? PlaceAboutSection.collapsedLines : null,
          overflow: collapsed ? TextOverflow.ellipsis : null,
          style: text.bodyLarge!.copyWith(color: context.palette.textSecondary),
        ),
        if (collapsible)
          TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(_expanded ? 'Thu gọn' : 'Xem thêm'),
          ),
      ],
    );
  }
}
