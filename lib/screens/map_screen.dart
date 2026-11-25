import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../constants/app_colors.dart';
import '../services/geocoding_service.dart';
import '../services/map_style.dart';
import '../services/route_planner.dart';
import '../services/routes_service.dart';
import 'route_point_picker.dart';

const _routeBlue = '#1A73E8';
const _routeCasing = '#1557B0';
const _routeAlt = '#A8B8D0';
const _routeAltCasing = '#7F93B2';

const _vietnamIslands = {
  'type': 'FeatureCollection',
  'features': [
    {
      'type': 'Feature',
      'properties': {'name': 'Quần đảo Hoàng Sa\n(Việt Nam)'},
      'geometry': {
        'type': 'Point',
        'coordinates': [111.9, 16.4],
      },
    },
    {
      'type': 'Feature',
      'properties': {'name': 'Quần đảo Trường Sa\n(Việt Nam)'},
      'geometry': {
        'type': 'Point',
        'coordinates': [114.2, 9.9],
      },
    },
  ],
};

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    this.destination,
    this.destinationName,
    this.routesService,
    this.styleLoader,
  });

  final LatLng? destination;
  final String? destinationName;
  final RoutesService? routesService;
  final MapStyleLoader? styleLoader;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final RoutePlanner _planner;
  MapLibreMapController? _controller;
  String? _style;
  bool _styleReady = false;
  List<RouteOption>? _drawnRoutes;
  int _drawnSelected = -1;
  LatLng? _drawnOrigin;
  LatLng? _drawnDestination;

  bool get _isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    _planner = RoutePlanner(
      service: widget.routesService ?? RoutesService(),
      origin: const LatLng(10.8061, 106.6262),
      originName: 'Trường ĐH Công Thương TP.HCM',
      destination: widget.destination ?? const LatLng(10.7725, 106.6980),
      destinationName: widget.destinationName ?? 'Chợ Bến Thành',
    )..addListener(_onPlannerChanged);
    if (_isSupported) {
      (widget.styleLoader ?? MapStyleLoader()).load().then((style) {
        if (mounted) setState(() => _style = style);
      });
      _planner.load();
    }
  }

  @override
  void dispose() {
    _planner
      ..removeListener(_onPlannerChanged)
      ..dispose();
    super.dispose();
  }

  Future<void> _pickPoint({required bool origin}) async {
    final picked = await Navigator.push<RoutePoint>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            RoutePointPicker(hint: origin ? 'Chọn điểm đi' : 'Chọn điểm đến'),
      ),
    );
    if (picked == null) return;
    if (origin) {
      _planner.setOrigin(picked.point, picked.name);
    } else {
      _planner.setDestination(picked.point, picked.name);
    }
  }

  void _onPlannerChanged() {
    if (!mounted) return;
    setState(() {});
    _syncMap();
  }

  Future<void> _onStyleLoaded() async {
    final controller = _controller;
    if (controller == null) return;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    await controller.addImage('vd-pin', await _pinImage(ratio), false, ratio);
    await controller.addGeoJsonSource('vd-routes', _features(const []));
    await controller.addGeoJsonSource('vd-endpoints', _features(const []));
    await controller.addGeoJsonSource('vd-islands', _vietnamIslands);
    await controller.addSymbolLayer(
      'vd-islands',
      'vd-islands-label',
      const SymbolLayerProperties(
        textField: ['get', 'name'],
        textFont: ['Noto Sans Italic'],
        textSize: 12,
        textColor: '#3D5A80',
        textHaloColor: '#FFFFFF',
        textHaloWidth: 1.2,
        textAllowOverlap: true,
      ),
      maxzoom: 9,
      enableInteraction: false,
    );
    for (final (id, color, width, selected) in [
      ('vd-route-alt-casing', _routeAltCasing, 9.0, false),
      ('vd-route-alt', _routeAlt, 6.0, false),
      ('vd-route-casing', _routeCasing, 10.0, true),
      ('vd-route', _routeBlue, 6.5, true),
    ]) {
      await controller.addLineLayer(
        'vd-routes',
        id,
        LineLayerProperties(
          lineColor: color,
          lineWidth: width,
          lineJoin: 'round',
          lineCap: 'round',
        ),
        filter: [
          '==',
          ['get', 'selected'],
          selected,
        ],
      );
    }
    await controller.addCircleLayer(
      'vd-endpoints',
      'vd-origin',
      const CircleLayerProperties(
        circleRadius: 7,
        circleColor: _routeBlue,
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3,
      ),
      filter: [
        '==',
        ['get', 'kind'],
        'origin',
      ],
    );
    await controller.addSymbolLayer(
      'vd-endpoints',
      'vd-destination',
      const SymbolLayerProperties(
        iconImage: 'vd-pin',
        iconAnchor: 'bottom',
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
      ),
      filter: [
        '==',
        ['get', 'kind'],
        'destination',
      ],
      enableInteraction: false,
    );
    controller.onFeatureTapped.add((_, _, id, layerId, _) {
      if (layerId.startsWith('vd-route-alt')) {
        _planner.selectRoute(int.tryParse(id) ?? -1);
      }
    });
    _styleReady = true;
    _drawnRoutes = null;
    _drawnOrigin = null;
    _drawnDestination = null;
    _syncMap();
  }

  Future<void> _syncMap() async {
    final controller = _controller;
    if (controller == null || !_styleReady) return;
    if (_drawnOrigin != _planner.origin ||
        _drawnDestination != _planner.destination) {
      _drawnOrigin = _planner.origin;
      _drawnDestination = _planner.destination;
      await controller.setGeoJsonSource(
        'vd-endpoints',
        _features([
          _point(_planner.origin, 'origin'),
          _point(_planner.destination, 'destination'),
        ]),
      );
    }
    final routes = _planner.routes;
    if (identical(routes, _drawnRoutes) &&
        _drawnSelected == _planner.selected) {
      return;
    }
    final fit = !identical(routes, _drawnRoutes);
    _drawnRoutes = routes;
    _drawnSelected = _planner.selected;
    await controller.setGeoJsonSource(
      'vd-routes',
      _features([
        for (var i = 0; i < routes.length; i++)
          {
            'type': 'Feature',
            'id': i,
            'properties': {'selected': i == _planner.selected},
            'geometry': {
              'type': 'LineString',
              'coordinates': [
                for (final p in routes[i].points) [p.longitude, p.latitude],
              ],
            },
          },
      ]),
    );
    if (fit) _fitRoute();
  }

  Map<String, dynamic> _features(List<Map<String, dynamic>> features) => {
    'type': 'FeatureCollection',
    'features': features,
  };

  Map<String, dynamic> _point(LatLng p, String kind) => {
    'type': 'Feature',
    'id': kind,
    'properties': {'kind': kind},
    'geometry': {
      'type': 'Point',
      'coordinates': [p.longitude, p.latitude],
    },
  };

  void _fitRoute() {
    final controller = _controller;
    if (controller == null || !mounted) return;
    final points = [
      _planner.origin,
      _planner.destination,
      ...?_planner.route?.points,
    ];
    final lats = points.map((p) => p.latitude);
    final lngs = points.map((p) => p.longitude);
    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(lats.reduce(min), lngs.reduce(min)),
          northeast: LatLng(lats.reduce(max), lngs.reduce(max)),
        ),
        left: 48,
        right: 48,
        top: top + 210,
        bottom: size.height * 0.28 + 24,
      ),
      duration: const Duration(milliseconds: 700),
    );
  }

  static Future<Uint8List> _pinImage(double ratio) async {
    const icon = Icons.location_on;
    final size = 44 * ratio;
    TextPainter glyph(Paint paint) => TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: size,
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          foreground: paint,
        ),
      ),
    )..layout();
    final outline = glyph(
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * ratio
        ..color = Colors.white,
    );
    final fill = glyph(Paint()..color = const Color(0xFFEA4335));
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    outline.paint(canvas, Offset.zero);
    fill.paint(canvas, Offset.zero);
    canvas.drawCircle(
      Offset(fill.width / 2, size * 0.375),
      size * 0.11,
      Paint()..color = const Color(0xFFA50E0E),
    );
    final image = await recorder.endRecording().toImage(
      outline.width.ceil(),
      outline.height.ceil(),
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isSupported) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chỉ đường')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Bản đồ hiện được cấu hình cho Android. Vui lòng chạy ứng dụng trên thiết bị hoặc giả lập Android.',
            ),
          ),
        ),
      );
    }
    final top = MediaQuery.paddingOf(context).top;
    final height = MediaQuery.sizeOf(context).height;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF2EFE9),
      body: Stack(
        children: [
          if (_style == null)
            const Center(child: CircularProgressIndicator())
          else
            MapLibreMap(
              styleString: _style!,
              initialCameraPosition: CameraPosition(
                target: LatLng(
                  (_planner.origin.latitude + _planner.destination.latitude) /
                      2,
                  (_planner.origin.longitude + _planner.destination.longitude) /
                      2,
                ),
                zoom: 12,
              ),
              onMapCreated: (controller) => _controller = controller,
              onStyleLoadedCallback: _onStyleLoaded,
              onMapLongClick: (_, point) =>
                  _planner.setDestination(point, 'Điểm đã ghim'),
              compassEnabled: true,
              compassViewPosition: CompassViewPosition.topRight,
              compassViewMargins: Point(16 * ratio, (top + 200) * ratio),
              attributionEnabled: false,
              tiltGesturesEnabled: true,
            ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RouteEndpointsCard(
                      planner: _planner,
                      onPickOrigin: () => _pickPoint(origin: true),
                      onPickDestination: () => _pickPoint(origin: false),
                    ),
                    const SizedBox(height: 10),
                    TravelModeBar(planner: _planner),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 12,
            bottom: height * 0.24 + 20,
            child: const MapAttribution(),
          ),
          Positioned(
            right: 16,
            bottom: height * 0.24 + 16,
            child: FloatingActionButton.small(
              heroTag: 'fit-route',
              backgroundColor: Colors.white,
              foregroundColor: _routeBlueColor,
              tooltip: 'Xem toàn tuyến',
              onPressed: _fitRoute,
              child: const Icon(Icons.zoom_out_map),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.24,
            minChildSize: 0.15,
            maxChildSize: 0.55,
            snap: true,
            builder: (context, controller) =>
                RouteSheet(planner: _planner, scrollController: controller),
          ),
        ],
      ),
    );
  }
}

const _routeBlueColor = Color(0xFF1A73E8);

class MapAttribution extends StatelessWidget {
  const MapAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Nguồn bản đồ'),
            content: const Text(
              'Dữ liệu bản đồ © những người đóng góp OpenStreetMap (ODbL).\n'
              'Bản đồ nền: OpenFreeMap, OpenMapTiles.\n'
              'Chỉ đường: OSRM, máy chủ FOSSGIS.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Đóng'),
              ),
            ],
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: Text(
            '© OpenStreetMap',
            style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ),
      ),
    );
  }
}

class RouteEndpointsCard extends StatelessWidget {
  const RouteEndpointsCard({
    super.key,
    required this.planner,
    this.onPickOrigin,
    this.onPickDestination,
  });

  final RoutePlanner planner;
  final VoidCallback? onPickOrigin;
  final VoidCallback? onPickDestination;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 3,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Quay lại',
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.maybePop(context),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _EndpointField(
                    icon: const Icon(
                      Icons.radio_button_checked,
                      color: _routeBlueColor,
                      size: 18,
                    ),
                    text: planner.originName,
                    onTap: onPickOrigin,
                  ),
                  const SizedBox(height: 8),
                  _EndpointField(
                    icon: const Icon(
                      Icons.location_on,
                      color: Color(0xFFEA4335),
                      size: 18,
                    ),
                    text: planner.destinationName,
                    onTap: onPickDestination,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Đổi điểm đi và điểm đến',
              icon: const Icon(Icons.swap_vert),
              onPressed: planner.swap,
            ),
          ],
        ),
      ),
    );
  }
}

class _EndpointField extends StatelessWidget {
  const _EndpointField({required this.icon, required this.text, this.onTap});

  final Widget icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        icon,
        const SizedBox(width: 10),
        Expanded(
          child: Material(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

const _modeIcons = {
  TravelMode.driving: Icons.directions_car,
  TravelMode.motorcycle: Icons.two_wheeler,
  TravelMode.walking: Icons.directions_walk,
};

const _modeNames = {
  TravelMode.driving: 'Ô tô',
  TravelMode.motorcycle: 'Xe máy',
  TravelMode.walking: 'Đi bộ',
};

class TravelModeBar extends StatelessWidget {
  const TravelModeBar({super.key, required this.planner});

  final RoutePlanner planner;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final mode in TravelMode.values)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: mode == TravelMode.values.last ? 0 : 8,
              ),
              child: _ModeChip(
                icon: _modeIcons[mode]!,
                label: planner.durations[mode] == null
                    ? _modeNames[mode]!
                    : formatDuration(planner.durations[mode]!),
                tooltip: _modeNames[mode]!,
                selected: planner.mode == mode,
                onTap: () => planner.setMode(mode),
              ),
            ),
          ),
      ],
    );
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? const Color(0xFF0B57D0) : AppColors.textSecondary;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected ? const Color(0xFFD3E3FD) : Colors.white,
        elevation: selected ? 0 : 2,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RouteSheet extends StatelessWidget {
  const RouteSheet({super.key, required this.planner, this.scrollController});

  final RoutePlanner planner;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final route = planner.route;
    return Material(
      color: Colors.white,
      elevation: 8,
      shadowColor: Colors.black38,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (planner.loading) ...[
            const Text(
              'Đang tìm đường...',
              style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ] else if (route == null) ...[
            Text(
              planner.error ?? 'Không tìm thấy đường đi.',
              style: const TextStyle(color: AppColors.danger, fontSize: 15),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: planner.load,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ),
          ] else ...[
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: formatDuration(route.durationSeconds),
                    style: const TextStyle(
                      color: Color(0xFF188038),
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: '  (${formatDistance(route.distanceMeters)})',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              planner.selected == 0
                  ? 'Tuyến đường nhanh nhất'
                  : 'Tuyến đường thay thế',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            if (planner.routes.length > 1) ...[
              const Divider(height: 28),
              const Text(
                'Các tuyến đường',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 4),
              for (var i = 0; i < planner.routes.length; i++)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  selected: i == planner.selected,
                  selectedColor: _routeBlueColor,
                  leading: Icon(_modeIcons[planner.mode]),
                  title: Text(
                    formatDuration(planner.routes[i].durationSeconds),
                  ),
                  subtitle: Text(
                    formatDistance(planner.routes[i].distanceMeters),
                  ),
                  trailing: i == planner.selected
                      ? const Icon(Icons.check_circle)
                      : null,
                  onTap: () => planner.selectRoute(i),
                ),
            ],
          ],
        ],
      ),
    );
  }
}
