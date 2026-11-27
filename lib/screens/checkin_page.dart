import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../models/place.dart';
import '../provider/checkin_provider.dart';
import '../provider/place_provider.dart';
import '../services/session_service.dart';
import '../utils/text_utils.dart';
import '../widgets/app_network_image.dart';

class CheckInPage extends StatefulWidget {
  const CheckInPage({super.key, this.initialPlace});

  final Place? initialPlace;

  @override
  State<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends State<CheckInPage> {
  final _search = TextEditingController();
  String _query = '';
  String _category = 'Tất cả';
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    if (widget.initialPlace != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showPlace(widget.initialPlace!);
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
    final note = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CheckInSheet(place: place, rating: rating),
    );
    if (note != null && mounted) {
      context.read<CheckInProvider>().add(place, note);
      setState(() => _tab = 1);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Đã check-in tại ${place.name}')),
      );
    }
  }

  Future<void> _removeEntry(CheckInEntry entry) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa check-in?'),
        content: Text('Xóa lịch sử tại ${entry.place.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Hủy')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Xóa')),
        ],
      ),
    );
    if (remove == true && mounted) context.read<CheckInProvider>().remove(entry);
  }

  @override
  Widget build(BuildContext context) {
    final checkIns = context.watch<CheckInProvider>();
    final placeProvider = context.watch<PlaceProvider>();
    final categories = ['Tất cả', ...placeProvider.categories.map((c) => c.name)];
    final places = placeProvider.search(
      query: _query,
      category: _category == 'Tất cả' ? null : _category,
    );

    return Scaffold(
      appBar: AppBar(title: Text(_tab == 0 ? 'Check-in địa điểm' : 'Lịch sử check-in')),
      body: _tab == 0
          ? Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _search,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Tìm địa danh hoặc tỉnh/thành (không cần dấu)',
                    ),
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    children: categories.map((category) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: _category == category,
                        onSelected: (_) => setState(() => _category = category),
                      ),
                    )).toList(),
                  ),
                ),
                Expanded(
                  child: places.isEmpty
                      ? const Center(child: Text('Không tìm thấy địa điểm phù hợp.'))
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: places.length,
                          itemBuilder: (context, index) {
                            final place = places[index];
                            final visited = checkIns.hasVisited(place.id);
                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () => _showPlace(place),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppNetworkImage(
                                      place.imageUrl,
                                      height: 150,
                                      width: double.infinity,
                                    ),
                                    ListTile(
                                      title: Text(place.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                      subtitle: Text('${place.location} · ${place.category} · ★ ${placeProvider.ratingOf(place)}'),
                                      trailing: visited ? const Icon(Icons.check_circle, color: AppColors.primary) : const Icon(Icons.chevron_right),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                                      child: FilledButton.tonalIcon(
                                        onPressed: () => _showPlace(place),
                                        icon: Icon(visited ? Icons.add_location_alt_outlined : Icons.location_on_outlined),
                                        label: Text(visited ? 'Check-in thêm lần nữa' : 'Xem và check-in'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            )
          : _history(checkIns.entries),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.place_outlined), label: 'Địa điểm'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Lịch sử'),
        ],
      ),
    );
  }

  Widget _history(List<CheckInEntry> entries) {
    if (entries.isEmpty) {
      return const Center(child: Text('Chưa có check-in. Hãy chọn một địa điểm.'));
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('${entries.length} lần check-in · ${context.read<CheckInProvider>().visitedPlaceCount} địa điểm',
            style: Theme.of(context).textTheme.titleMedium),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(SessionService.usesFirebase(context)
              ? 'Vị trí chưa được xác minh bằng GPS.'
              : 'Lịch sử chỉ lưu trong phiên hiện tại; vị trí chưa được xác minh bằng GPS.'),
        ),
        ...entries.map((entry) => Card(
          child: ListTile(
            leading: const CircleAvatar(backgroundColor: AppColors.accent, child: Icon(Icons.location_on_outlined, color: AppColors.primary)),
            title: Text(entry.place.name),
            subtitle: Text('${entry.place.location}\n${formatDate(entry.createdAt)} ${entry.createdAt.hour.toString().padLeft(2, '0')}:${entry.createdAt.minute.toString().padLeft(2, '0')}${entry.note.isEmpty ? '' : '\n${entry.note}'}'),
            isThreeLine: true,
            trailing: IconButton(tooltip: 'Xóa check-in', onPressed: () => _removeEntry(entry), icon: const Icon(Icons.delete_outline)),
          ),
        )),
      ],
    );
  }
}

/// Sheet xem địa danh và nhập ghi chú. Tự giữ controller để không bị huỷ khi
/// sheet còn đang chạy hiệu ứng đóng.
class _CheckInSheet extends StatefulWidget {
  const _CheckInSheet({required this.place, required this.rating});

  final Place place;
  final double rating;

  @override
  State<_CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends State<_CheckInSheet> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AppNetworkImage(
                widget.place.imageUrl,
                height: 180,
                width: double.infinity,
              ),
            ),
            const SizedBox(height: 16),
            Text(widget.place.name, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text('${widget.place.location} · ${widget.place.category} · ★ ${widget.rating}'),
            const SizedBox(height: 12),
            Text(widget.place.description, style: const TextStyle(height: 1.5)),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              maxLength: 500,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Ghi chú hành trình (không bắt buộc)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Check-in được ghi nhận thủ công; ứng dụng chưa xác minh GPS.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context, _note.text.trim()),
                icon: const Icon(Icons.add_location_alt_outlined),
                label: const Text('Xác nhận check-in'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
