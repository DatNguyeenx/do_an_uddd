import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show LatLng;
import 'package:provider/provider.dart';

import '../../models/place.dart';
import '../../provider/place_provider.dart';
import '../../provider/user_location_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/distance.dart';
import '../../widgets/app_filter_chip.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/featured_place_card.dart';
import '../../widgets/loading_skeleton.dart';
import '../../widgets/place_card.dart';
import '../../widgets/section_header.dart';
import 'explore_header.dart';
import 'place_actions.dart';
import 'place_search_field.dart';
import 'province_picker_sheet.dart';

/// Tab Khám phá: tìm không dấu, lọc tỉnh/thành và loại hình, xếp theo khoảng
/// cách khi bật "Gần tôi".
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, required this.onOpenCheckIn});

  final VoidCallback onOpenCheckIn;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  static const featuredCount = 5;

  final _searchController = TextEditingController();
  final _allPlacesKey = GlobalKey();
  String _query = '';
  String? _province;
  String? _category;
  bool _nearMe = false;
  bool _showSuggestions = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _query.trim().isNotEmpty || _province != null || _category != null;

  void _clearQuery() {
    _searchController.clear();
    setState(() {
      _query = '';
      _showSuggestions = false;
    });
  }

  void _clearFilters() {
    _clearQuery();
    setState(() {
      _province = null;
      _category = null;
    });
  }

  Future<void> _pickProvince(List<String> provinces) async {
    final picked = await showProvincePicker(
      context,
      provinces: provinces,
      selected: _province,
    );
    if (picked == null || !mounted) return;
    setState(() => _province = picked.isEmpty ? null : picked);
  }

  Future<void> _toggleNearMe() async {
    if (_nearMe) {
      setState(() => _nearMe = false);
      return;
    }
    final location = context.read<UserLocationProvider>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _nearMe = true);
    final result = await location.locate();
    if (!mounted || result.point != null) return;
    setState(() => _nearMe = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(result.error ?? 'Không lấy được vị trí hiện tại.'),
          action: result.deniedForever
              ? SnackBarAction(
                  label: 'Mở Cài đặt',
                  onPressed: location.openSettings,
                )
              : null,
        ),
      );
  }

  void _scrollToAllPlaces() {
    final target = _allPlacesKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final places = context.watch<PlaceProvider>();
    final location = context.watch<UserLocationProvider>();
    final me = _nearMe && !location.isLocating ? location.point : null;
    var results = places.search(
      query: _query,
      province: _province,
      category: _category,
    );
    if (me != null) {
      results = sortByDistance(results, me.latitude, me.longitude);
    }
    final suggestions = _query.trim().isEmpty || !_showSuggestions
        ? const <Place>[]
        : places.search(query: _query).take(5).toList();
    final provinces = places.provinces.map((p) => p.name).toList()..sort();
    final showFeatured = places.isLoaded && !_hasFilters && me == null;

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.sm,
            AppSpace.lg,
            0,
          ),
          sliver: SliverList.list(
            children: [
              const ExploreHeader(),
              const Gap(AppSpace.md),
              PlaceSearchField(
                controller: _searchController,
                suggestions: suggestions,
                onChanged: (value) => setState(() {
                  _query = value;
                  _showSuggestions = true;
                }),
                onSubmitted: () => setState(() => _showSuggestions = false),
                onClear: _clearQuery,
                onOpenFilter: () => _pickProvince(provinces),
                onSuggestionSelected: (place) {
                  FocusScope.of(context).unfocus();
                  setState(() => _showSuggestions = false);
                  openPlaceDetail(context, place);
                },
              ),
              const Gap(AppSpace.md),
              ExploreQuickActions(
                nearMeSelected: _nearMe,
                locating: _nearMe && location.isLocating,
                onNearMe: location.isLocating ? null : _toggleNearMe,
                onMap: () => Navigator.pushNamed(context, '/map'),
                onCheckIn: widget.onOpenCheckIn,
              ),
              const Gap(AppSpace.lg),
            ],
          ),
        ),
        SliverToBoxAdapter(child: _filterChips(places)),
        if (showFeatured) ..._featured(places),
        SliverToBoxAdapter(
          key: _allPlacesKey,
          child: Padding(
            padding: const EdgeInsets.only(
              top: AppSpace.xl,
              bottom: AppSpace.sm,
            ),
            child: _hasFilters
                ? SectionHeader(
                    title: '${results.length} địa danh',
                    actionLabel: 'Xóa bộ lọc',
                    onAction: _clearFilters,
                  )
                : SectionHeader(
                    title: 'Tất cả địa danh',
                    caption: '${results.length} địa danh',
                  ),
          ),
        ),
        ..._results(places, results, me),
      ],
    );
  }

  /// Chip tỉnh đang lọc (nếu có) đứng đầu, tách khỏi nhóm chip loại hình.
  Widget _filterChips(PlaceProvider places) {
    final province = _province;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: AppSpace.screen,
      child: Row(
        children: [
          if (province != null) ...[
            AppFilterChip(
              label: province,
              icon: Icons.location_city_rounded,
              selected: true,
              onSelected: (_) => _pickProvince(
                places.provinces.map((p) => p.name).toList()..sort(),
              ),
              onDeleted: () => setState(() => _province = null),
            ),
            const Gap(AppSpace.md),
          ],
          AppFilterChip(
            label: 'Tất cả',
            selected: _category == null,
            onSelected: (_) => setState(() => _category = null),
          ),
          for (final category in places.categories.map((c) => c.name)) ...[
            const Gap(AppSpace.sm),
            AppFilterChip(
              label: category,
              selected: _category == category,
              onSelected: (selected) =>
                  setState(() => _category = selected ? category : null),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _featured(PlaceProvider places) {
    final top = [...places.search()]
      ..sort((a, b) => places.ratingOf(b).compareTo(places.ratingOf(a)));
    if (top.isEmpty) return const [];
    return [
      const SliverToBoxAdapter(child: Gap(AppSpace.xl)),
      SliverToBoxAdapter(
        child: SectionHeader(
          title: 'Nổi bật',
          actionLabel: 'Xem tất cả',
          onAction: _scrollToAllPlaces,
        ),
      ),
      const SliverToBoxAdapter(child: Gap(AppSpace.sm)),
      SliverToBoxAdapter(
        child: SizedBox(
          // FeaturedPlaceCard rộng 250, tỉ lệ 5:6.
          height: 300,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpace.screen,
            itemCount: top.take(featuredCount).length,
            separatorBuilder: (_, _) => const Gap(AppSpace.md),
            itemBuilder: (context, index) {
              final place = top[index];
              return FeaturedPlaceCard(
                place: withLiveRating(places, place),
                onTap: () => openPlaceDetail(context, place),
                isFavorite: places.isFavorite(place.id),
                onToggleFavorite: () => toggleFavorite(context, places, place),
              );
            },
          ),
        ),
      ),
    ];
  }

  List<Widget> _results(PlaceProvider places, List<Place> results, LatLng? me) {
    const padding = EdgeInsets.fromLTRB(
      AppSpace.lg,
      0,
      AppSpace.lg,
      AppSpace.xl,
    );
    if (!places.isLoaded) {
      return [
        SliverPadding(
          padding: padding,
          sliver: SliverList.separated(
            itemCount: 3,
            separatorBuilder: (_, _) => const Gap(AppSpace.md),
            itemBuilder: (_, _) => const PlaceCardSkeleton(),
          ),
        ),
      ];
    }
    if (places.places.isEmpty && places.lastError != null) {
      return const [
        SliverPadding(
          padding: padding,
          sliver: SliverToBoxAdapter(
            child: ErrorBanner(
              icon: Icons.wifi_off_rounded,
              message: 'Không tải được danh sách địa danh. Kiểm tra mạng rồi mở lại ứng dụng.',
            ),
          ),
        ),
      ];
    }
    if (results.isEmpty) {
      return [
        SliverPadding(
          padding: padding,
          sliver: SliverToBoxAdapter(
            child: places.places.isEmpty
                ? const EmptyState(
                    icon: Icons.travel_explore_rounded,
                    title: 'Chưa có địa danh nào',
                  )
                : const EmptyState(
                    icon: Icons.travel_explore_rounded,
                    title: 'Không tìm thấy địa danh phù hợp',
                    message: 'Thử từ khóa khác hoặc bỏ bớt bộ lọc.',
                  ),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: padding,
        sliver: SliverList.separated(
          itemCount: results.length,
          separatorBuilder: (_, _) => const Gap(AppSpace.md),
          itemBuilder: (context, index) {
            final place = results[index];
            final km = me == null
                ? null
                : distanceToPlace(place, me.latitude, me.longitude);
            return PlaceCard(
              place: withLiveRating(places, place),
              onTap: () => openPlaceDetail(context, place),
              isFavorite: places.isFavorite(place.id),
              onToggleFavorite: () => toggleFavorite(context, places, place),
              extraInfo: km == null ? null : formatDistance(km),
            );
          },
        ),
      ),
    ];
  }
}
