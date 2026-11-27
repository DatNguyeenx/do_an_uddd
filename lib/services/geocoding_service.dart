import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre_gl/maplibre_gl.dart';

import '../config/map_config.dart';

class RoutePoint {
  const RoutePoint({required this.name, required this.point, this.detail});

  final String name;
  final String? detail;
  final LatLng point;
}

class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.name,
    this.detail,
  });

  final String placeId;
  final String name;
  final String? detail;
}

class GeocodingService {
  GeocodingService({
    http.Client? client,
    this.baseUrl = MapConfig.restBaseUrl,
    this.apiKey = MapConfig.apiKey,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;
  final String apiKey;

  Future<Object?> _get(String path, Map<String, String> query) async {
    if (apiKey.isEmpty) return null;
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/$path')
                .replace(queryParameters: {...query, 'api_key': apiKey}),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        debugPrint('Goong $path ${response.statusCode}: ${response.body}');
        return null;
      }
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) {
      debugPrint('Goong $path lỗi: $e');
      return null;
    }
  }

  Future<List<PlaceSuggestion>?> autocomplete(
    String input, {
    LatLng? near,
  }) async {
    final data = await _get('Place/AutoComplete', {
      'input': input,
      'limit': '8',
      if (near != null)
        'location':
            '${near.latitude.toStringAsFixed(6)},${near.longitude.toStringAsFixed(6)}',
    });
    return data == null ? null : parseSuggestions(data);
  }

  Future<RoutePoint?> detail(PlaceSuggestion suggestion) async {
    final data = await _get('Place/Detail', {'place_id': suggestion.placeId});
    final point = data == null ? null : parseLocation(data);
    if (point == null) return null;
    return RoutePoint(
      name: suggestion.name,
      detail: suggestion.detail,
      point: point,
    );
  }

  static List<PlaceSuggestion> parseSuggestions(Object? data) {
    final predictions = data is Map ? data['predictions'] : null;
    if (predictions is! List) return const [];
    return [
      for (final p in predictions)
        if (p is Map && p['place_id'] is String)
          PlaceSuggestion(
            placeId: p['place_id'] as String,
            name: _formatting(p, 'main_text') ?? '${p['description'] ?? ''}',
            detail: _formatting(p, 'secondary_text'),
          ),
    ];
  }

  static String? _formatting(Map prediction, String key) {
    final formatting = prediction['structured_formatting'];
    final value = formatting is Map ? formatting[key] : null;
    return value is String && value.isNotEmpty ? value : null;
  }

  static LatLng? parseLocation(Object? data) {
    final result = data is Map ? data['result'] : null;
    final geometry = result is Map ? result['geometry'] : null;
    final location = geometry is Map ? geometry['location'] : null;
    if (location is! Map) return null;
    final lat = location['lat'];
    final lng = location['lng'];
    if (lat is! num || lng is! num) return null;
    return LatLng(lat.toDouble(), lng.toDouble());
  }
}

/// Lý do không lấy được vị trí, để màn hình chọn cách xử lý phù hợp.
enum LocationFailure {
  serviceDisabled,
  denied,
  deniedForever,
  timeout,
  unknown,
}

class LocationResult {
  const LocationResult({
    this.point,
    this.error,
    this.deniedForever = false,
    this.reason,
  });

  final LatLng? point;
  final String? error;

  /// Quyền bị từ chối hẳn, chỉ bật lại được trong Cài đặt.
  final bool deniedForever;

  /// Lý do do [LocationService] đặt; kết quả tạo tay có thể bỏ trống.
  final LocationFailure? reason;

  /// `null` khi đã có vị trí.
  LocationFailure? get failure => point != null
      ? null
      : reason ??
            (deniedForever
                ? LocationFailure.deniedForever
                : LocationFailure.unknown);
}

class LocationService {
  const LocationService();

  Future<LocationResult> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult(
          error: 'Hãy bật định vị (GPS) trên máy.',
          reason: LocationFailure.serviceDisabled,
        );
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          error: 'Quyền vị trí đã bị tắt. Hãy bật lại trong Cài đặt.',
          deniedForever: true,
        );
      }
      if (permission == LocationPermission.denied) {
        return const LocationResult(
          error: 'Ứng dụng chưa được cấp quyền vị trí.',
          reason: LocationFailure.denied,
        );
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return LocationResult(
        point: LatLng(position.latitude, position.longitude),
      );
    } on TimeoutException {
      return const LocationResult(
        error: 'Lấy vị trí quá lâu, vui lòng thử lại.',
        reason: LocationFailure.timeout,
      );
    } catch (e) {
      debugPrint('Lỗi lấy vị trí: $e');
      return const LocationResult(error: 'Không lấy được vị trí hiện tại.');
    }
  }

  Future<bool> openSettings() async {
    try {
      return await Geolocator.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  /// Mở trang bật GPS của máy.
  Future<bool> openLocationSettings() async {
    try {
      return await Geolocator.openLocationSettings();
    } catch (_) {
      return false;
    }
  }
}
