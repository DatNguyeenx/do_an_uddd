import 'dart:async';

import 'package:do_an/config/checkin_config.dart';
import 'package:do_an/models/place.dart';
import 'package:do_an/services/checkin_verifier.dart';
import 'package:do_an/services/geocoding_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_location.dart';

const _place = Place(
  id: 'p1',
  name: 'Vịnh Hạ Long',
  location: 'Quảng Ninh',
  category: 'Biển',
  rating: 4.8,
  reviewCount: 10,
  description: '',
  imageUrl: '',
  lat: 20.9101,
  lng: 107.1839,
);

const _noCoordinates = Place(
  id: 'p2',
  name: 'Chưa có toạ độ',
  location: '',
  category: '',
  rating: 0,
  reviewCount: 0,
  description: '',
  imageUrl: '',
);

Future<CheckInCheck> _verifyAt(double meters) {
  final location = FakeLocation()..standNear(_place, meters: meters);
  return CheckInVerifier(location.current).verify(_place);
}

void main() {
  test('bán kính mặc định là 500 m', () {
    expect(checkInRadiusMeters, 500);
  });

  group('trong và ngoài bán kính', () {
    test('đứng tại địa danh và cách 499 m thì được check-in', () async {
      expect(await _verifyAt(0), isA<CheckInAllowed>());
      final near = await _verifyAt(499);
      expect(near, isA<CheckInAllowed>());
      expect((near as CheckInAllowed).distanceMeters, closeTo(499, 0.01));
    });

    test('đúng 500 m vẫn được, 501 m thì không', () async {
      expect(await _verifyAt(500), isA<CheckInAllowed>());
      expect(await _verifyAt(501), isA<CheckInTooFar>());
    });

    test('so sánh theo mét đã làm tròn, khớp với số hiện cho người dùng', () {
      expect(isWithinCheckInRadius(500), isTrue);
      expect(isWithinCheckInRadius(500.4), isTrue);
      expect(isWithinCheckInRadius(500.6), isFalse);
      expect(isWithinCheckInRadius(120, radiusMeters: 100), isFalse);
    });

    test('ở xa thì báo khoảng cách và bán kính cần', () async {
      final far = await _verifyAt(12300);
      expect(far, isA<CheckInTooFar>());
      expect(
        far.message,
        'Bạn đang cách Vịnh Hạ Long 12,3 km. Cần ở trong 500 m để check-in.',
      );
      expect(
        (await _verifyAt(850)).message,
        'Bạn đang cách Vịnh Hạ Long 850 m. Cần ở trong 500 m để check-in.',
      );
    });
  });

  group('lỗi vị trí', () {
    test('địa danh không có toạ độ thì không hỏi vị trí', () async {
      final location = FakeLocation();
      final check = await CheckInVerifier(location.current)
          .verify(_noCoordinates);
      expect(check, isA<CheckInNoCoordinates>());
      expect(location.calls, 0);
    });

    for (final failure in LocationFailure.values) {
      test('báo lỗi ${failure.name}', () async {
        final location = FakeLocation(LocationResult(reason: failure));
        final check = await CheckInVerifier(location.current).verify(_place);
        expect(check, isA<CheckInLocationFailed>());
        expect((check as CheckInLocationFailed).failure, failure);
        expect(check.message, isNotEmpty);
      });
    }

    test('kết quả cũ chỉ có cờ deniedForever vẫn hiểu đúng', () {
      expect(
        const LocationResult(deniedForever: true).failure,
        LocationFailure.deniedForever,
      );
      expect(
        const LocationResult(error: 'lỗi').failure,
        LocationFailure.unknown,
      );
    });

    test('GPS không trả lời thì hết giờ, không chờ mãi', () async {
      final never = Completer<LocationResult>();
      final check = await CheckInVerifier(
        () => never.future,
        timeout: const Duration(milliseconds: 20),
      ).verify(_place);
      expect(check, isA<CheckInLocationFailed>());
      expect((check as CheckInLocationFailed).failure, LocationFailure.timeout);
    });
  });
}
