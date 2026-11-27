import 'package:flutter/foundation.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show LatLng;

import '../services/geocoding_service.dart';

/// Vị trí người dùng trong phiên hiện tại, chỉ giữ trong bộ nhớ.
/// Chỉ xin quyền khi gọi [locate].
class UserLocationProvider extends ChangeNotifier {
  UserLocationProvider([this._service = const LocationService()]);

  final LocationService _service;
  LatLng? _point;
  bool _locating = false;
  bool _disposed = false;

  LatLng? get point => _point;
  bool get isLocating => _locating;

  Future<LocationResult> locate() async {
    _locating = true;
    notifyListeners();
    final result = await _service.current();
    if (_disposed) return result;
    _locating = false;
    if (result.point != null) _point = result.point;
    notifyListeners();
    return result;
  }

  Future<bool> openSettings() => _service.openSettings();

  Future<bool> openLocationSettings() => _service.openLocationSettings();

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
