import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../provider/place_provider.dart';
import '../services/geocoding_service.dart';

class RoutePointPicker extends StatefulWidget {
  const RoutePointPicker({
    super.key,
    required this.hint,
    this.geocoding,
    this.location = const LocationService(),
  });

  final String hint;
  final GeocodingService? geocoding;
  final LocationService location;

  @override
  State<RoutePointPicker> createState() => _RoutePointPickerState();
}

class _RoutePointPickerState extends State<RoutePointPicker> {
  final _controller = TextEditingController();
  late final GeocodingService _geocoding =
      widget.geocoding ?? GeocodingService();
  List<RoutePoint>? _addresses;
  String? _searched;
  bool _searching = false;
  bool _locating = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _query => _controller.text.trim();

  Future<void> _searchAddress() async {
    final query = _query;
    if (query.isEmpty || _searching) return;
    setState(() {
      _searching = true;
      _error = null;
    });
    final results = await _geocoding.search(query);
    if (!mounted) return;
    setState(() {
      _searching = false;
      _searched = query;
      _addresses = results ?? const [];
      if (results == null) _error = 'Không tìm được địa chỉ, thử lại sau.';
    });
  }

  Future<void> _useMyLocation() async {
    setState(() {
      _locating = true;
      _error = null;
    });
    final result = await widget.location.current();
    if (!mounted) return;
    final point = result.point;
    if (point == null) {
      setState(() {
        _locating = false;
        _error = result.error;
      });
      return;
    }
    Navigator.pop(context, RoutePoint(name: 'Vị trí của bạn', point: point));
  }

  @override
  Widget build(BuildContext context) {
    final query = _query;
    final places = context
        .watch<PlaceProvider>()
        .search(query: query)
        .where((p) => p.hasCoordinates)
        .take(query.isEmpty ? 6 : 20)
        .toList();
    final showAddresses = _searched != null && _searched == query;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: widget.hint,
            border: InputBorder.none,
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _searchAddress(),
        ),
        actions: [
          if (query.isNotEmpty)
            IconButton(
              tooltip: 'Xoá',
              icon: const Icon(Icons.close),
              onPressed: () => setState(_controller.clear),
            ),
        ],
      ),
      body: ListView(
        children: [
          if (_searching || _locating) const LinearProgressIndicator(),
          ListTile(
            leading: const Icon(Icons.my_location, color: Color(0xFF1A73E8)),
            title: const Text('Vị trí của bạn'),
            onTap: _locating ? null : _useMyLocation,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
          if (query.isNotEmpty && !showAddresses)
            ListTile(
              leading: const Icon(Icons.travel_explore),
              title: Text('Tìm địa chỉ “$query”'),
              onTap: _searchAddress,
            ),
          if (showAddresses)
            for (final address in _addresses!)
              _PointTile(icon: Icons.place_outlined, point: address),
          if (showAddresses && _addresses!.isEmpty && _error == null)
            const ListTile(
              leading: Icon(Icons.search_off),
              title: Text('Không tìm thấy địa chỉ phù hợp'),
            ),
          if (places.isNotEmpty) const Divider(height: 1),
          for (final place in places)
            _PointTile(
              icon: Icons.photo_camera_outlined,
              point: RoutePoint(
                name: place.name,
                detail: place.location,
                point: LatLng(place.lat!, place.lng!),
              ),
            ),
        ],
      ),
    );
  }
}

class _PointTile extends StatelessWidget {
  const _PointTile({required this.icon, required this.point});

  final IconData icon;
  final RoutePoint point;

  @override
  Widget build(BuildContext context) {
    final detail = point.detail;
    return ListTile(
      leading: Icon(icon, color: AppColors.textSecondary),
      title: Text(point.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: detail == null || detail.isEmpty
          ? null
          : Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis),
      onTap: () => Navigator.pop(context, point),
    );
  }
}
