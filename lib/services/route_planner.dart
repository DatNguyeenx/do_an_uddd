import 'package:flutter/foundation.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import 'routes_service.dart';

class RoutePlanner extends ChangeNotifier {
  RoutePlanner({
    required this.service,
    required this.origin,
    required this.originName,
    required this.destination,
    required this.destinationName,
  });

  final RoutesService service;

  LatLng origin;
  String originName;
  LatLng destination;
  String destinationName;

  TravelMode mode = TravelMode.driving;
  List<RouteOption> routes = const [];
  int selected = 0;
  bool loading = false;
  String? error;
  final Map<TravelMode, double> durations = {};

  int _request = 0;
  bool _disposed = false;

  RouteOption? get route => selected < routes.length ? routes[selected] : null;

  Future<void> load() async {
    final request = ++_request;
    loading = true;
    error = null;
    routes = const [];
    selected = 0;
    durations.clear();
    _notify();

    final main = service.computeRoutes(
      origin: origin,
      destination: destination,
      mode: mode,
    );
    final others = {
      for (final other in TravelMode.values.where((m) => m != mode))
        other: service.computeRoutes(
          origin: origin,
          destination: destination,
          mode: other,
        ),
    };

    final result = await main;
    if (request != _request || _disposed) return;
    routes = result.routes;
    error = result.error;
    loading = false;
    if (result.routes.isNotEmpty) {
      durations[mode] = result.routes.first.durationSeconds;
    }
    _notify();

    for (final entry in others.entries) {
      final other = await entry.value;
      if (request != _request || _disposed) return;
      if (other.routes.isNotEmpty) {
        durations[entry.key] = other.routes.first.durationSeconds;
        _notify();
      }
    }
  }

  Future<void> setMode(TravelMode value) async {
    if (value == mode) return;
    mode = value;
    await load();
  }

  Future<void> setOrigin(LatLng point, String name) async {
    origin = point;
    originName = name;
    await load();
  }

  Future<void> setDestination(LatLng point, String name) async {
    destination = point;
    destinationName = name;
    await load();
  }

  Future<void> swap() async {
    final point = origin;
    origin = destination;
    destination = point;
    final name = originName;
    originName = destinationName;
    destinationName = name;
    await load();
  }

  void selectRoute(int index) {
    if (index < 0 || index >= routes.length || index == selected) return;
    selected = index;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
