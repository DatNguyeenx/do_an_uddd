import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/place_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/place_card.dart';
import 'place_actions.dart';

/// Tab "Đã lưu": các địa danh người dùng bấm trái tim.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final places = context.watch<PlaceProvider>();
    final favorites = places.favoritePlaces;
    final text = context.text;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.lg,
            AppSpace.lg,
            AppSpace.lg,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Đã lưu', style: text.headlineSmall),
                const Gap(AppSpace.xs),
                Text(
                  '${favorites.length} địa danh đã lưu',
                  style: text.bodySmall!.copyWith(
                    color: context.palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            0,
            AppSpace.lg,
            AppSpace.xl,
          ),
          sliver: favorites.isEmpty
              ? const SliverToBoxAdapter(
                  child: EmptyState(
                    icon: Icons.favorite_rounded,
                    title: 'Chưa lưu địa danh nào',
                    message: 'Bấm trái tim trên ảnh để lưu lại nơi muốn đến.',
                  ),
                )
              : SliverList.separated(
                  itemCount: favorites.length,
                  separatorBuilder: (_, _) => const Gap(AppSpace.md),
                  itemBuilder: (context, index) {
                    final place = favorites[index];
                    return PlaceCard(
                      place: withLiveRating(places, place),
                      onTap: () => openPlaceDetail(context, place),
                      isFavorite: true,
                      onToggleFavorite: () =>
                          toggleFavorite(context, places, place),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
