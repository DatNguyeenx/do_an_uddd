import 'dart:async';

import '../config/checkin_config.dart';
import '../models/place.dart';
import '../utils/distance.dart';
import 'geocoding_service.dart';

/// Kết quả kiểm tra trước khi ghi check-in.
sealed class CheckInCheck {
  const CheckInCheck();

  /// Câu báo cho người dùng; `null` khi được check-in.
  String? get message;
}

class CheckInAllowed extends CheckInCheck {
  const CheckInAllowed(this.distanceMeters);

  final double distanceMeters;

  @override
  String? get message => null;
}

class CheckInTooFar extends CheckInCheck {
  const CheckInTooFar({
    required this.placeName,
    required this.distanceMeters,
    this.radiusMeters = checkInRadiusMeters,
  });

  final String placeName;
  final double distanceMeters;
  final double radiusMeters;

  @override
  String get message =>
      'Bạn đang cách $placeName ${formatDistance(distanceMeters / 1000)}. '
      'Cần ở trong ${formatDistance(radiusMeters / 1000)} để check-in.';
}

class CheckInNoCoordinates extends CheckInCheck {
  const CheckInNoCoordinates();

  @override
  String get message => 'Địa danh này chưa có tọa độ nên chưa check-in được.';
}

class CheckInLocationFailed extends CheckInCheck {
  const CheckInLocationFailed(this.failure);

  final LocationFailure failure;

  @override
  String get message => switch (failure) {
    LocationFailure.serviceDisabled => 'GPS đang tắt. Bật định vị rồi thử lại.',
    LocationFailure.denied =>
      'Cần quyền vị trí để xác nhận bạn đang ở địa danh.',
    LocationFailure.deniedForever =>
      'Quyền vị trí đã bị tắt. Bật lại trong Cài đặt để check-in.',
    LocationFailure.timeout =>
      'Lấy vị trí quá lâu. Ra chỗ thoáng hơn rồi thử lại.',
    LocationFailure.unknown => 'Không lấy được vị trí hiện tại. Thử lại nhé.',
  };
}

/// So khoảng cách (đã làm tròn tới mét, giống số hiện cho người dùng)
/// với bán kính; đúng bằng bán kính vẫn được check-in.
bool isWithinCheckInRadius(
  double distanceMeters, {
  double radiusMeters = checkInRadiusMeters,
}) => distanceMeters.round() <= radiusMeters;

/// Kiểm tra vị trí [lat], [lng] có đủ gần [place] không.
CheckInCheck checkInDistance(
  Place place,
  double lat,
  double lng, {
  double radiusMeters = checkInRadiusMeters,
}) {
  final km = distanceToPlace(place, lat, lng);
  if (km == null) return const CheckInNoCoordinates();
  final meters = km * 1000;
  return isWithinCheckInRadius(meters, radiusMeters: radiusMeters)
      ? CheckInAllowed(meters)
      : CheckInTooFar(
          placeName: place.name,
          distanceMeters: meters,
          radiusMeters: radiusMeters,
        );
}

/// Lấy vị trí hiện tại rồi kiểm tra bán kính check-in.
class CheckInVerifier {
  CheckInVerifier(
    this._locate, {
    this.radiusMeters = checkInRadiusMeters,
    this.timeout = checkInLocationTimeout,
  });

  final Future<LocationResult> Function() _locate;
  final double radiusMeters;
  final Duration timeout;

  Future<CheckInCheck> verify(Place place) async {
    // Không có toạ độ thì khỏi xin quyền vị trí.
    if (!place.hasCoordinates) return const CheckInNoCoordinates();
    final LocationResult result;
    try {
      result = await _locate().timeout(timeout);
    } on TimeoutException {
      return const CheckInLocationFailed(LocationFailure.timeout);
    }
    final point = result.point;
    if (point == null) {
      return CheckInLocationFailed(result.failure ?? LocationFailure.unknown);
    }
    return checkInDistance(
      place,
      point.latitude,
      point.longitude,
      radiusMeters: radiusMeters,
    );
  }
}
