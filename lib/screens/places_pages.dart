import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show LatLng;
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/place.dart';
import '../models/review.dart';
import '../provider/checkin_provider.dart';
import '../provider/place_provider.dart';
import '../provider/profile_provider.dart';
import '../provider/user_location_provider.dart';
import '../utils/distance.dart';
import '../utils/text_utils.dart';
import '../widgets/app_network_image.dart';
import '../widgets/notification_bell.dart';
import '../widgets/rating_stars.dart';
import '../widgets/review_photos.dart';
import 'checkin_page.dart';
import '../services/link_launcher.dart';
import '../services/session_service.dart';
import '../utils/external_links.dart';
import 'map_screen.dart';
import '../theme/app_palette.dart';

void _openPlace(BuildContext context, Place place) => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlaceDetailPage(placeId: place.id)),
    );

// -----------------------------------------------------------------------------
// Thẻ địa danh
// -----------------------------------------------------------------------------

class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.place, this.distanceKm});

  final Place place;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final places = context.watch<PlaceProvider>();
    final isFavorite = places.isFavorite(place.id);
    final rating = places.ratingOf(place);
    final reviewCount = places.reviewCountOf(place);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openPlace(context, place),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 180,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AppNetworkImage(place.imageUrl),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _FavoriteButton(
                      isFavorite: isFavorite,
                      onPressed: () {
                      if (SessionService.requireLogin(context, action: 'lưu địa danh yêu thích')) {
                        places.toggleFavorite(place.id);
                      }
                    },
                    ),
                  ),
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: _Pill(
                      icon: Icons.star_rounded,
                      iconColor: AppColors.star,
                      label: rating == 0 ? 'Mới' : rating.toStringAsFixed(1),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  _LocationRow(place.location),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _Tag(place.category),
                      Text(
                        '$reviewCount đánh giá',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (distanceKm != null) _DistanceLabel(distanceKm!),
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
}

class _DistanceLabel extends StatelessWidget {
  const _DistanceLabel(this.km, {this.prefix = ''});

  final double km;
  final String prefix;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.near_me, size: 14, color: AppColors.primary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '$prefix${formatDistance(km)}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      );
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.isFavorite, required this.onPressed});

  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 1,
        child: IconButton(
          tooltip: isFavorite ? 'Bỏ yêu thích' : 'Lưu yêu thích',
          visualDensity: VisualDensity.compact,
          onPressed: onPressed,
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? AppColors.danger : AppColors.textPrimary,
            size: 20,
          ),
        ),
      );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, this.iconColor});

  final IconData icon;
  final String label;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: iconColor ?? AppColors.primary),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}

class _LocationRow extends StatelessWidget {
  const _LocationRow(this.location, {this.fontSize = 14});

  final String location;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(
            Icons.location_on_outlined,
            size: fontSize + 2,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              location,
              style: TextStyle(
                fontSize: fontSize,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      );
}

// -----------------------------------------------------------------------------
// Khám phá
// -----------------------------------------------------------------------------

/// Tìm kiếm không dấu, gợi ý khi gõ, lọc theo tỉnh/thành và loại hình.
class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, required this.onOpenCheckIn});

  final VoidCallback onOpenCheckIn;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _query = '';
  String? _province;
  String? _category;
  bool _nearMe = false;
  bool _showSuggestions = false;

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _query.trim().isNotEmpty || _province != null || _category != null;

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _showSuggestions = false;
      _province = null;
      _category = null;
    });
  }

  Future<void> _pickProvince(List<String> provinces) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => _ProvincePicker(
        provinces: provinces,
        selected: _province,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _province = picked.isEmpty ? null : picked);
  }

  Future<void> _toggleNearMe(bool selected) async {
    if (!selected) {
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
    final categories = places.categories.map((c) => c.name).toList();
    final provinces = places.provinces.map((p) => p.name).toList()..sort();

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    const Icon(Icons.explore, color: AppColors.primary),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Việt Đi',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Chỉ đường',
                      onPressed: () => Navigator.pushNamed(context, '/map'),
                      icon: const Icon(
                        Icons.map_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Check-in và lịch sử',
                      onPressed: widget.onOpenCheckIn,
                      icon: const Icon(
                        Icons.add_location_alt_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const NotificationBell(color: AppColors.primary),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Việt Nam, đi và khám phá',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tìm một điểm đến cho hành trình tiếp theo.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) => setState(() {
                    _query = value;
                    _showSuggestions = true;
                  }),
                  onSubmitted: (_) => setState(() => _showSuggestions = false),
                  decoration: InputDecoration(
                    hintText: 'Tìm tên địa danh (vd: ha long, da lat)',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Xóa từ khóa',
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                  ),
                ),
                if (suggestions.isNotEmpty)
                  _Suggestions(
                    places: suggestions,
                    onSelected: (place) {
                      _searchFocusNode.unfocus();
                      setState(() => _showSuggestions = false);
                      _openPlace(context, place);
                    },
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: MediaQuery.textScalerOf(context).scale(40),
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                children: [
                  FilterChip(
                    avatar: _nearMe && location.isLocating
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.near_me_outlined, size: 18),
                    label: const Text('Gần tôi'),
                    selected: _nearMe,
                    showCheckmark: false,
                    onSelected: location.isLocating ? null : _toggleNearMe,
                  ),
                  const SizedBox(width: 8),
                  InputChip(
                    avatar: const Icon(Icons.location_city_outlined, size: 18),
                    label: Text(_province ?? 'Tỉnh/thành'),
                    selected: _province != null,
                    showCheckmark: false,
                    onPressed: () => _pickProvince(provinces),
                    onDeleted: _province == null
                        ? null
                        : () => setState(() => _province = null),
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Tất cả'),
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                  for (final category in categories) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      onSelected: (selected) => setState(
                        () => _category = selected ? category : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Khám phá địa danh',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${results.length} địa danh',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_hasFilters)
                    TextButton.icon(
                      onPressed: _clearFilters,
                      icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                      label: const Text('Xóa bộ lọc'),
                    ),
                ],
              ),
            ),
          ),
          if (!places.isLoaded)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (results.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyState(
                icon: Icons.travel_explore,
                message: places.places.isEmpty
                    ? 'Chưa có dữ liệu địa danh.'
                    : 'Không tìm thấy địa danh phù hợp',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: results.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (context, index) => PlaceCard(
                  place: results[index],
                  distanceKm: me == null
                      ? null
                      : distanceToPlace(
                          results[index],
                          me.latitude,
                          me.longitude,
                        ),
                ),
              ),
            ),
        ],
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.places, required this.onSelected});

  final List<Place> places;
  final ValueChanged<Place> onSelected;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(top: 6),
        child: Column(
          children: [
            for (final place in places)
              ListTile(
                dense: true,
                leading: const Icon(
                  Icons.place_outlined,
                  color: AppColors.primary,
                ),
                title: Text(
                  place.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(place.location),
                trailing: const Icon(Icons.north_west, size: 16),
                onTap: () => onSelected(place),
              ),
          ],
        ),
      );
}

/// Danh sách tỉnh/thành có ô tìm nhanh. Trả về tên tỉnh, hoặc chuỗi rỗng
/// khi chọn "Tất cả".
class _ProvincePicker extends StatefulWidget {
  const _ProvincePicker({required this.provinces, required this.selected});

  final List<String> provinces;
  final String? selected;

  @override
  State<_ProvincePicker> createState() => _ProvincePickerState();
}

class _ProvincePickerState extends State<_ProvincePicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = normalizeVietnamese(_query.trim());
    final items = widget.provinces
        .where((p) => q.isEmpty || normalizeVietnamese(p).contains(q))
        .toList();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .6,
        child: Column(
          children: [
            const Text(
              'Lọc theo tỉnh/thành',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Tìm tỉnh/thành',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  if (q.isEmpty)
                    _option(context, 'Tất cả tỉnh/thành', '',
                        widget.selected == null),
                  for (final p in items)
                    _option(context, p, p, widget.selected == p),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(
    BuildContext context,
    String label,
    String value,
    bool selected,
  ) =>
      ListTile(
        title: Text(label),
        trailing: selected
            ? const Icon(Icons.check, color: AppColors.primary)
            : null,
        onTap: () => Navigator.pop(context, value),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: AppColors.textMuted),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
}

// -----------------------------------------------------------------------------
// Yêu thích
// -----------------------------------------------------------------------------

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<PlaceProvider>().favoritePlaces;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Đã lưu',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${favorites.length} địa danh đã lưu',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (favorites.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyState(
              icon: Icons.favorite_border,
              message:
                  'Chưa có địa danh yêu thích nào.\nBấm biểu tượng trái tim để lưu địa danh.',
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverList.separated(
              itemCount: favorites.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) =>
                  PlaceCard(place: favorites[index]),
            ),
          ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Chi tiết địa danh
// -----------------------------------------------------------------------------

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
        body: const _EmptyState(
          icon: Icons.location_off_outlined,
          message: 'Địa danh này không còn hiển thị.',
        ),
      );
    }

    final isFavorite = places.isFavorite(place.id);
    final hasCheckedIn = context.watch<CheckInProvider>().hasVisited(place.id);
    final reviews = places.reviewsFor(place.id);
    final visitorPhotos = places.visitorPhotosOf(place.id);
    final rating = places.ratingOf(place);
    final reviewCount = places.reviewCountOf(place);
    final me = context.watch<UserLocationProvider>().point;
    final distanceKm =
        me == null ? null : distanceToPlace(place, me.latitude, me.longitude);
    final userId = context.watch<ProfileProvider>().userId;
    final myReview = userId == null
        ? null
        : places.reviewBy(placeId: place.id, authorId: userId);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 260,
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.textPrimary,
            automaticallyImplyLeading: false,
            // Nút tròn nền trắng để luôn đọc được cả khi nằm trên ảnh.
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: Colors.white,
                shape: const CircleBorder(),
                elevation: 1,
                child: IconButton(
                  tooltip: 'Quay lại',
                  padding: EdgeInsets.zero,
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back, size: 20),
                ),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: _FavoriteButton(
                  isFavorite: isFavorite,
                  onPressed: () {
                      if (SessionService.requireLogin(context, action: 'lưu địa danh yêu thích')) {
                        places.toggleFavorite(place.id);
                      }
                    },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: AppNetworkImage(place.imageUrl),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList.list(
              children: [
                Text(
                  place.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                _LocationRow(place.address, fontSize: 15),
                if (distanceKm != null) ...[
                  const SizedBox(height: 6),
                  _DistanceLabel(distanceKm, prefix: 'Cách bạn '),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _Tag(place.category),
                    RatingStars(rating: rating, size: 18),
                    Text(
                      rating == 0
                          ? 'Chưa có đánh giá'
                          : '${rating.toStringAsFixed(1)} · $reviewCount đánh giá',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: place.hasCoordinates
                            ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MapScreen(
                                      destination:
                                          LatLng(place.lat!, place.lng!),
                                      destinationName: place.name,
                                    ),
                                  ),
                                )
                            : null,
                        icon: const Icon(Icons.map_outlined),
                        label: Text(
                          place.hasCoordinates ? 'Xem bản đồ' : 'Chưa có toạ độ',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CheckInPage(initialPlace: place),
                          ),
                        ),
                        icon: Icon(
                          hasCheckedIn
                              ? Icons.check_circle_outline
                              : Icons.add_location_alt_outlined,
                        ),
                        label: Text(hasCheckedIn ? 'Check-in lại' : 'Check-in'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const _SectionTitle('Giới thiệu'),
                const SizedBox(height: 8),
                Text(
                  place.description,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                _NearbyServicesSection(place: place),
                const SizedBox(height: 28),
                if (visitorPhotos.isNotEmpty) ...[
                  _VisitorPhotosSection(photos: visitorPhotos),
                  const SizedBox(height: 28),
                ],
                Row(
                  children: [
                    const Expanded(child: _SectionTitle('Đánh giá')),
                    // Mỗi người chỉ có một đánh giá cho mỗi địa danh.
                    if (myReview == null)
                      Flexible(
                        child: TextButton.icon(
                          onPressed: () {
                            if (SessionService.requireLogin(context, action: 'viết đánh giá')) {
                              showReviewSheet(context, place);
                            }
                          },
                          icon: const Icon(Icons.rate_review_outlined),
                          label: const Text('Viết đánh giá'),
                        ),
                      )
                    else if (!myReview.isHidden)
                      Flexible(
                        child: TextButton.icon(
                          onPressed: () => showReviewSheet(
                            context,
                            place,
                            existing: myReview,
                          ),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Sửa đánh giá'),
                        ),
                      ),
                  ],
                ),
                if (myReview != null && myReview.isHidden)
                  const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'Đánh giá của bạn đã bị quản trị viên ẩn.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                const SizedBox(height: 8),
                if (reviews.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'Chưa có nhận xét nào. Hãy là người đầu tiên chia sẻ trải nghiệm!',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                else
                  for (final review in reviews) _ReviewTile(review: review),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NearbyServicesSection extends StatelessWidget {
  const _NearbyServicesSection({required this.place});

  final Place place;

  Future<void> _open(BuildContext context, Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await context.read<LinkLauncher>().open(uri);
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Không mở được liên kết. Vui lòng thử lại.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Lưu trú & ăn uống'),
          const SizedBox(height: 4),
          const Text(
            'Mở Google Maps hoặc Booking.com để tìm quanh địa danh.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: () => _open(context, ExternalLinks.hotelsNear(place)),
                icon: const Icon(Icons.hotel_outlined),
                label: const Text('Khách sạn gần đây'),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    _open(context, ExternalLinks.restaurantsNear(place)),
                icon: const Icon(Icons.restaurant_outlined),
                label: const Text('Quán ăn gần đây'),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    _open(context, ExternalLinks.bookingSearch(place)),
                icon: const Icon(Icons.open_in_new),
                label: const Text('Đặt phòng trên Booking.com'),
              ),
            ],
          ),
        ],
      );
}

class _VisitorPhotosSection extends StatelessWidget {
  const _VisitorPhotosSection({required this.photos});

  static const preview = 6;

  final List<String> photos;

  void _openAll(BuildContext context) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VisitorPhotosPage(
            title: 'Ảnh từ du khách',
            photos: photos,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final shown = photos.take(preview).toList();
    final more = photos.length - shown.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: _SectionTitle('Ảnh từ du khách')),
            Flexible(
              child: TextButton(
                onPressed: () => _openAll(context),
                child: Text('Xem tất cả (${photos.length})'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (_, constraints) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < shown.length; i++)
                PhotoThumbnail(
                  url: shown[i],
                  size: (constraints.maxWidth - 16) / 3,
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
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
      );
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final isMine = review.authorId != null &&
        review.authorId == context.read<ProfileProvider>().userId;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.accent,
                  child: Text(
                    review.author.isEmpty ? '?' : review.author[0],
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isMine ? '${review.author} (bạn)' : review.author,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        formatDate(review.createdAt),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                RatingStars(rating: review.stars.toDouble(), size: 16),
                if (isMine)
                  IconButton(
                    tooltip: 'Xóa đánh giá của bạn',
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(Icons.delete_outline, size: 20),
                  )
                else
                  const SizedBox(width: 8),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(review.content, style: const TextStyle(height: 1.4)),
            ),
            if (review.photos.isNotEmpty) ...[
              const SizedBox(height: 10),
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

/// Mở form đánh giá cho [place]. Truyền [existing] để sửa đánh giá đã gửi.
Future<void> showReviewSheet(
  BuildContext context,
  Place place, {
  Review? existing,
}) async {
  final submitted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _ReviewForm(place: place, existing: existing),
  );
  if (submitted == true && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
      SnackBar(
        content: Text(
          existing == null
              ? 'Cảm ơn bạn đã đánh giá!'
              : 'Đã cập nhật đánh giá của bạn',
        ),
      ),
    );
  }
}

class _ReviewForm extends StatefulWidget {
  const _ReviewForm({required this.place, this.existing});

  final Place place;
  final Review? existing;

  @override
  State<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<_ReviewForm> {
  static const minLength = 10;
  final _formKey = GlobalKey<FormState>();
  late final _content = TextEditingController(text: widget.existing?.content);
  late int _stars = widget.existing?.stars ?? 0;
  late List<String> _photos = widget.existing?.photos ?? const [];
  bool _starsError = false;
  bool _uploading = false;

  @override
  void dispose() {
    _content.dispose();
    super.dispose();
  }

  void _submit() {
    final formOk = _formKey.currentState!.validate();
    setState(() => _starsError = _stars == 0);
    if (!formOk || _stars == 0 || _uploading) return;
    final places = context.read<PlaceProvider>();
    final existing = widget.existing;
    if (existing != null) {
      places.updateReview(
        existing.id,
        stars: _stars,
        content: _content.text,
        photos: _photos,
      );
    } else {
      final profile = context.read<ProfileProvider>();
      places.addReview(
        placeId: widget.place.id,
        author: profile.name,
        authorId: profile.userId!,
        stars: _stars,
        content: _content.text,
        photos: _photos,
      );
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.existing == null
                    ? 'Đánh giá ${widget.place.name}'
                    : 'Sửa đánh giá ${widget.place.name}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    IconButton(
                      tooltip: '$i sao',
                      onPressed: () => setState(() {
                        _stars = i;
                        _starsError = false;
                      }),
                      icon: Icon(
                        i <= _stars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: AppColors.star,
                        size: 36,
                      ),
                    ),
                ],
              ),
              if (_starsError)
                const Center(
                  child: Text(
                    'Vui lòng chọn số sao',
                    style: TextStyle(color: AppColors.danger, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _content,
                minLines: 3,
                maxLines: 5,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Nhận xét của bạn',
                  hintText: 'Chia sẻ trải nghiệm thực tế tại địa danh này',
                  alignLabelWithHint: true,
                ),
                validator: (v) => (v?.trim().length ?? 0) < minLength
                    ? 'Nhận xét cần ít nhất $minLength ký tự'
                    : null,
              ),
              const SizedBox(height: 4),
              ReviewPhotoPicker(
                initial: _photos,
                onChanged: (photos) => _photos = photos,
                onUploadingChanged: (v) => setState(() => _uploading = v),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _uploading ? null : _submit,
                  child: Text(
                    _uploading
                        ? 'Đang tải ảnh lên...'
                        : widget.existing == null
                            ? 'Gửi đánh giá'
                            : 'Lưu thay đổi',
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
