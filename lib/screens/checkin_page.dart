import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../provider/checkin_provider.dart';
import '../provider/place_provider.dart';
import '../provider/user_location_provider.dart';
import '../services/checkin_verifier.dart';
import '../services/geocoding_service.dart';
import '../services/session_service.dart';
import '../theme/app_theme.dart';
import '../utils/text_utils.dart';
import '../widgets/app_button.dart';
import '../widgets/app_filter_chip.dart';
import '../widgets/app_network_image.dart';
import '../widgets/empty_state.dart';
import '../widgets/meta_row.dart';
import 'checkin_sheet.dart';

/// Chọn địa danh để check-in (tab Địa điểm) và xem lại các lần đã check-in.
class CheckInPage extends StatefulWidget {
  const CheckInPage({super.key, this.initialPlace, this.showHistory = false});

  /// Mở sẵn sheet check-in cho địa danh này (khi vào từ trang chi tiết).
  final Place? initialPlace;

  /// Mở thẳng tab Lịch sử (vào từ trang Cá nhân).
  final bool showHistory;

  @override
  State<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends State<CheckInPage> {
  final _search = TextEditingController();
  String _query = '';
  String? _category;
  late int _tab = widget.showHistory ? 1 : 0;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialPlace;
    if (initial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showPlace(initial);
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _showPlace(Place place) async {
    if (!SessionService.requireLogin(context, action: 'check-in')) return;
    final rating = context.read<PlaceProvider>().ratingOf(place);
    final location = context.read<UserLocationProvider>();
    final verifier = CheckInVerifier(location.locate);
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CheckInSheet(
        place: place,
        rating: rating,
        verify: () => verifier.verify(place),
        openSettings: (failure) async {
          if (failure == LocationFailure.serviceDisabled) {
            await location.openLocationSettings();
          } else {
            await location.openSettings();
          }
        },
      ),
    );
    if (note != null && mounted) {
      context.read<CheckInProvider>().add(place, note);
      setState(() => _tab = 1);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Đã check-in tại ${place.name}')));
    }
  }

  Future<void> _removeEntry(CheckInEntry entry) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa check-in?'),
        content: Text('Xóa lịch sử tại ${entry.place.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (remove == true && mounted) {
      context.read<CheckInProvider>().remove(entry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final checkIns = context.watch<CheckInProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Check-in địa điểm' : 'Lịch sử check-in'),
      ),
      body: _tab == 0 ? _placeList(checkIns) : _history(checkIns),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.place_outlined),
            selectedIcon: Icon(Icons.place_rounded),
            label: 'Địa điểm',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_rounded),
            label: 'Lịch sử',
          ),
        ],
      ),
    );
  }

  Widget _placeList(CheckInProvider checkIns) {
    final placeProvider = context.watch<PlaceProvider>();
    final places = placeProvider.search(query: _query, category: _category);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.lg,
            AppSpace.sm,
          ),
          child: TextField(
            controller: _search,
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search_rounded),
              hintText: 'Tìm địa danh, tỉnh thành…',
              hintMaxLines: 2,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            0,
            AppSpace.lg,
            AppSpace.sm,
          ),
          child: Row(
            children: [
              AppFilterChip(
                label: 'Tất cả',
                selected: _category == null,
                onSelected: (_) => setState(() => _category = null),
              ),
              for (final category in placeProvider.categories.map(
                (c) => c.name,
              )) ...[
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
        ),
        Expanded(
          child: places.isEmpty
              ? const SingleChildScrollView(
                  padding: EdgeInsets.all(AppSpace.lg),
                  child: EmptyState(
                    icon: Icons.travel_explore_rounded,
                    title: 'Không tìm thấy địa điểm phù hợp',
                    message: 'Thử từ khóa khác hoặc chọn loại hình khác.',
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpace.lg),
                  itemCount: places.length,
                  separatorBuilder: (_, _) => const Gap(AppSpace.md),
                  itemBuilder: (context, index) {
                    final place = places[index];
                    return _CheckInPlaceCard(
                      place: place,
                      rating: placeProvider.ratingOf(place),
                      visited: checkIns.hasVisited(place.id),
                      onTap: () => _showPlace(place),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _history(CheckInProvider checkIns) {
    final entries = checkIns.entries;
    if (entries.isEmpty) {
      return const SingleChildScrollView(
        padding: EdgeInsets.all(AppSpace.lg),
        child: EmptyState(
          icon: Icons.add_location_alt_outlined,
          title: 'Chưa có check-in',
          message: 'Hãy chọn một địa điểm ở tab Địa điểm.',
        ),
      );
    }
    final palette = context.palette;
    final text = context.text;
    return ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        Text(
          '${entries.length} lần check-in · ${checkIns.visitedPlaceCount} địa điểm',
          style: text.titleMedium,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
          child: Text(
            SessionService.usesFirebase(context)
                ? 'Check-in chỉ được ghi khi bạn ở gần địa danh.'
                : 'Lịch sử chỉ lưu trong phiên hiện tại.',
            style: text.bodySmall!.copyWith(color: palette.textSecondary),
          ),
        ),
        for (final entry in entries) ...[
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: palette.primaryContainer,
                child: Icon(
                  Icons.location_on_outlined,
                  color: palette.onPrimaryContainer,
                ),
              ),
              title: Text(entry.place.name),
              subtitle: Text(
                [
                  entry.place.location,
                  '${formatDate(entry.createdAt)} '
                      '${entry.createdAt.hour.toString().padLeft(2, '0')}:'
                      '${entry.createdAt.minute.toString().padLeft(2, '0')}',
                  if (entry.note.isNotEmpty) entry.note,
                ].join('\n'),
                style: text.bodySmall!.copyWith(color: palette.textSecondary),
              ),
              isThreeLine: true,
              trailing: IconButton(
                tooltip: 'Xóa check-in',
                onPressed: () => _removeEntry(entry),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ),
          ),
          const Gap(AppSpace.sm),
        ],
      ],
    );
  }
}

class _CheckInPlaceCard extends StatelessWidget {
  const _CheckInPlaceCard({
    required this.place,
    required this.rating,
    required this.visited,
    required this.onTap,
  });

  final Place place;
  final double rating;
  final bool visited;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: AppNetworkImage(place.imageUrl),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpace.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(place.name, style: context.text.titleSmall),
                      ),
                      if (visited)
                        Icon(
                          Icons.check_circle_rounded,
                          color: palette.success,
                          semanticLabel: 'Đã check-in',
                        ),
                    ],
                  ),
                  const Gap(AppSpace.xs),
                  MetaRow(
                    icon: Icons.location_on_outlined,
                    items: [
                      place.location,
                      place.category,
                      '${rating.toStringAsFixed(1)} sao',
                    ],
                  ),
                  const Gap(AppSpace.md),
                  AppButton.tonal(
                    label: visited
                        ? 'Check-in thêm lần nữa'
                        : 'Xem và check-in',
                    icon: visited
                        ? Icons.add_location_alt_outlined
                        : Icons.location_on_outlined,
                    small: true,
                    onPressed: onTap,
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
