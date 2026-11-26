import 'dart:math' as math;

import 'package:do_an/models/place.dart';
import 'package:do_an/utils/distance.dart';
import 'package:flutter_test/flutter_test.dart';

Place _place(String id, {double? lat, double? lng}) => Place(
  id: id,
  name: id,
  location: '',
  category: '',
  rating: 0,
  reviewCount: 0,
  description: '',
  imageUrl: '',
  lat: lat,
  lng: lng,
);

void main() {
  group('haversineKm', () {
    test('cùng một điểm bằng 0', () {
      expect(haversineKm(21.0285, 105.8542, 21.0285, 105.8542), 0);
    });

    test('1 độ vĩ dọc kinh tuyến khoảng 111,19 km', () {
      expect(
        haversineKm(10, 106, 11, 106),
        closeTo(6371 * math.pi / 180, 1e-6),
      );
    });

    test('hai cực cách nhau nửa vòng Trái Đất', () {
      expect(haversineKm(90, 0, -90, 0), closeTo(6371 * math.pi, 1e-6));
    });

    test('đối xứng và khớp các khoảng cách đã biết', () {
      // Hồ Gươm – Nhà thờ Đức Bà Sài Gòn: khoảng 1.140 km đường chim bay.
      final hnHcm = haversineKm(21.0285, 105.8542, 10.7798, 106.6990);
      expect(hnHcm, closeTo(1140, 10));
      expect(haversineKm(10.7798, 106.6990, 21.0285, 105.8542), hnHcm);
      // London – Paris khoảng 344 km.
      expect(haversineKm(51.5074, -0.1278, 48.8566, 2.3522), closeTo(344, 2));
    });
  });

  group('formatDistance', () {
    test('dưới 1 km hiện bằng mét', () {
      expect(formatDistance(0), '0 m');
      expect(formatDistance(0.0504), '50 m');
      expect(formatDistance(0.85), '850 m');
      expect(formatDistance(0.9994), '999 m');
    });

    test('từ 1 km dùng dấu phẩy thập phân', () {
      expect(formatDistance(0.9996), '1,0 km');
      expect(formatDistance(1), '1,0 km');
      expect(formatDistance(12.34), '12,3 km');
      expect(formatDistance(99.94), '99,9 km');
    });

    test('từ 100 km làm tròn, nhóm nghìn bằng dấu chấm', () {
      expect(formatDistance(99.96), '100 km');
      expect(formatDistance(345.6), '346 km');
      expect(formatDistance(1137.8), '1.138 km');
    });
  });

  group('sortByDistance', () {
    test('gần đến xa, thiếu toạ độ xếp cuối theo thứ tự cũ', () {
      final places = [
        _place('khong-1'),
        _place('xa', lat: 16.0, lng: 108.0),
        _place('gan', lat: 21.03, lng: 105.85),
        _place('khong-2', lat: 21.0),
        _place('vua', lat: 20.25, lng: 105.9),
      ];
      final sorted = sortByDistance(places, 21.0285, 105.8542);
      expect(sorted.map((p) => p.id), [
        'gan',
        'vua',
        'xa',
        'khong-1',
        'khong-2',
      ]);
      expect(places.first.id, 'khong-1');
    });

    test('distanceToPlace trả null khi thiếu toạ độ', () {
      expect(distanceToPlace(_place('a'), 0, 0), isNull);
      expect(
        distanceToPlace(_place('b', lat: 0, lng: 1), 0, 0),
        closeTo(111.19, 0.01),
      );
    });
  });
}
