import 'package:do_an/models/place.dart';
import 'package:do_an/services/geocoding_service.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show LatLng;

/// Vị trí giả: đổi [result] giữa chừng để giả người dùng di chuyển hoặc
/// tắt GPS. Đếm số lần mở Cài đặt để kiểm tra nút trong thông báo.
class FakeLocation extends LocationService {
  FakeLocation([this.result = const LocationResult()]);

  LocationResult result;
  int calls = 0;
  int appSettingsOpened = 0;
  int locationSettingsOpened = 0;

  /// Đứng cách [place] [meters] mét về phía bắc.
  void standNear(Place place, {double meters = 0}) {
    result = LocationResult(
      point: LatLng(place.lat! + meters / 111194.93, place.lng!),
    );
  }

  @override
  Future<LocationResult> current() async {
    calls++;
    return result;
  }

  @override
  Future<bool> openSettings() async {
    appSettingsOpened++;
    return true;
  }

  @override
  Future<bool> openLocationSettings() async {
    locationSettingsOpened++;
    return true;
  }
}
