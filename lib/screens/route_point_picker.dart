import 'dart:async';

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
    this.near,
    this.geocoding,
    this.location = const LocationService(),
    this.debounce = const Duration(milliseconds: 350),
  });

  final String hint;
  final LatLng? near;
  final GeocodingService? geocoding;
  final LocationService location;
  final Duration debounce;

  @override
  State<RoutePointPicker> createState() => _RoutePointPickerState();
}

class _RoutePointPickerState extends State<RoutePointPicker> {
  final _controller = TextEditingController();
  late final GeocodingService _geocoding =
      widget.geocoding ?? GeocodingService();
  Timer? _timer;
  List<PlaceSuggestion> _suggestions = const [];
  int _request = 0;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  String get _query => _controller.text.trim();

  void _onChanged(String _) {
    _timer?.cancel();
    final query = _query;
    final request = ++_request;
    setState(() {
      _error = null;
      if (query.isEmpty) _suggestions = const [];
    });
    if (query.length < 2) return;
    _timer = Timer(widget.debounce, () async {
      final results = await _geocoding.autocomplete(query, near: widget.near);
      if (!mounted || request != _request) return;
      setState(() {
        _suggestions = results ?? const [];
        if (results == null) _error = 'Không tìm được địa điểm, thử lại sau.';
      });
    });
  }

  Future<void> _pickSuggestion(PlaceSuggestion suggestion) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final point = await _geocoding.detail(suggestion);
    if (!mounted) return;
    if (point == null) {
      setState(() {
        _busy = false;
        _error = 'Không lấy được vị trí của địa điểm này.';
      });
      return;
    }
    Navigator.pop(context, point);
  }

  Future<void> _useMyLocation() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await widget.location.current();
    if (!mounted) return;
    final point = result.point;
    if (point == null) {
      setState(() {
        _busy = false;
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
        .take(query.isEmpty ? 6 : 5)
        .toList();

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
          onChanged: _onChanged,
        ),
        actions: [
          if (query.isNotEmpty)
            IconButton(
              tooltip: 'Xoá',
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                _onChanged('');
              },
            ),
        ],
      ),
      body: ListView(
        children: [
          if (_busy) const LinearProgressIndicator(),
          ListTile(
            leading: const Icon(Icons.my_location, color: Color(0xFF1A73E8)),
            title: const Text('Vị trí của bạn'),
            onTap: _busy ? null : _useMyLocation,
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                _error!,
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
          for (final place in places)
            _tile(
              icon: Icons.photo_camera_outlined,
              name: place.name,
              detail: place.location,
              onTap: () => Navigator.pop(
                context,
                RoutePoint(
                  name: place.name,
                  detail: place.location,
                  point: LatLng(place.lat!, place.lng!),
                ),
              ),
            ),
          if (places.isNotEmpty && _suggestions.isNotEmpty)
            const Divider(height: 1),
          for (final suggestion in _suggestions)
            _tile(
              icon: Icons.place_outlined,
              name: suggestion.name,
              detail: suggestion.detail,
              onTap: _busy ? null : () => _pickSuggestion(suggestion),
            ),
        ],
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String name,
    String? detail,
    VoidCallback? onTap,
  }) => ListTile(
    leading: Icon(icon, color: AppColors.textSecondary),
    title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
    subtitle: detail == null || detail.isEmpty
        ? null
        : Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis),
    onTap: onTap,
  );
}
