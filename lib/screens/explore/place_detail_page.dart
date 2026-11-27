import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/checkin_provider.dart';
import '../../provider/place_provider.dart';
import '../../provider/user_location_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/distance.dart';
import '../../widgets/empty_state.dart';
import 'nearby_services_section.dart';
import 'place_actions.dart';
import 'place_hero.dart';
import 'place_info_sections.dart';
import 'review_section.dart';
import 'visitor_photos_section.dart';

class PlaceDetailPage extends StatelessWidget {
  const PlaceDetailPage({super.key, required this.placeId});

  final String placeId;

  @override
  Widget build(BuildContext context) {
    final places = context.watch<PlaceProvider>();
    final place = places.byId(placeId);

    // Địa danh có thể bị admin xoá hoặc ẩn khi người dùng đang xem.
    if (place == null || place.isHidden) {
      return Scaffold(
        appBar: AppBar(),
        body: const Padding(
          padding: EdgeInsets.all(AppSpace.lg),
          child: EmptyState(
            icon: Icons.location_off_outlined,
            title: 'Địa danh này không còn hiển thị',
          ),
        ),
      );
    }

    final hasCheckedIn = context.watch<CheckInProvider>().hasVisited(place.id);
    final visitorPhotos = places.visitorPhotosOf(place.id);
    final me = context.watch<UserLocationProvider>().point;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          PlaceHeroAppBar(
            place: place,
            isFavorite: places.isFavorite(place.id),
            onToggleFavorite: () => toggleFavorite(context, places, place),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              0,
              AppSpace.lg,
              AppSpace.xl,
            ),
            // Một khối không lười: chiều dài cuộn biết chính xác ngay, không bị
            // nhảy khi cuộn xuống mục Đánh giá (SliverList chỉ ước lượng).
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PlaceTitleBlock(
                    place: place,
                    rating: places.ratingOf(place),
                    reviewCount: places.reviewCountOf(place),
                    distanceKm: me == null
                        ? null
                        : distanceToPlace(place, me.latitude, me.longitude),
                  ),
                  const Gap(AppSpace.lg),
                  PlacePrimaryActions(place: place, hasCheckedIn: hasCheckedIn),
                  const Gap(AppSpace.xl),
                  PlaceAboutSection(description: place.description),
                  const Gap(AppSpace.xl),
                  NearbyServicesSection(place: place),
                  const Gap(AppSpace.xl),
                  if (visitorPhotos.isNotEmpty) ...[
                    VisitorPhotosSection(photos: visitorPhotos),
                    const Gap(AppSpace.xl),
                  ],
                  ReviewSection(place: place),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
