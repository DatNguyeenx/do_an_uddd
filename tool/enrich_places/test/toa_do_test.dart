import 'package:do_an/data/places_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../src/bang_tinh.dart';
import '../src/toa_do.dart';

void main() {
  test('khoảng cách Hà Nội – TP.HCM khoảng 1.140 km', () {
    final km = khoangCachKm(21.0285, 105.8542, 10.7769, 106.7009);
    expect(km, closeTo(1140, 15));
  });

  test('khoảng cách một điểm tới chính nó là 0', () {
    expect(khoangCachKm(16.0, 108.0, 16.0, 108.0), 0);
  });

  test('toàn bộ 90 địa danh mẫu nằm trong Việt Nam', () {
    for (final p in samplePlaces) {
      expect(trongVietNam(p.lat!, p.lng!), isTrue, reason: p.name);
    }
  });

  test('tâm 34 tỉnh mới nằm trong Việt Nam', () {
    for (final t in BangTinh.docFile().tinhMoi) {
      expect(trongVietNam(t.tamLat, t.tamLng), isTrue, reason: t.id);
    }
  });

  test('các điểm ngoài lãnh thổ bị loại', () {
    final ngoai = {
      'Viêng Chăn': [17.97, 102.63],
      'Phnôm Pênh': [11.56, 104.92],
      'Côn Minh': [25.04, 102.71],
      'Nam Ninh': [22.82, 108.32],
      'Bangkok': [13.75, 100.50],
      'Pakse (Lào)': [15.12, 105.78],
      'Xiêm Riệp': [13.36, 103.86],
      'Hải Nam': [19.20, 109.70],
      'giữa Biển Đông': [14.00, 112.00],
      'toạ độ 0,0': [0.0, 0.0],
      'đảo ngược lat/lng': [105.85, 21.03],
    };
    for (final e in ngoai.entries) {
      expect(trongVietNam(e.value[0], e.value[1]), isFalse, reason: e.key);
    }
  });

  test('các đảo xa bờ được tính là trong lãnh thổ', () {
    expect(trongVietNam(8.68, 106.61), isTrue); // Côn Đảo
    expect(trongVietNam(10.23, 103.96), isTrue); // Phú Quốc
    expect(trongVietNam(16.53, 111.61), isTrue); // Hoàng Sa
    expect(trongVietNam(8.64, 111.92), isTrue); // Trường Sa
    expect(trongVietNam(20.13, 107.73), isTrue); // Bạch Long Vĩ
    expect(vungDaoXaCua(8.68, 106.61), 'Côn Đảo');
    expect(vungDaoXaCua(21.0, 105.8), isNull);
  });

  test('mức lệch và điểm khoảng cách', () {
    expect(mucLech(0.5), MucLech.khop);
    expect(mucLech(7), MucLech.gan);
    expect(mucLech(25), MucLech.lech);
    expect(mucLech(300), MucLech.xa);
    expect(diemKhoangCach(1), 1);
    expect(diemKhoangCach(null), 0.3);
    expect(diemKhoangCach(500), 0);
    expect(diemKhoangCach(5), greaterThan(diemKhoangCach(20)));
  });

  test('địa danh mẫu nằm trong bán kính thô quanh tâm tỉnh đang gán', () {
    final bang = BangTinh.docFile();
    for (final p in samplePlaces) {
      final t = bang.tra(p.location)!.tinh;
      if (vungDaoXaCua(p.lat!, p.lng!) != null) continue;
      final km = khoangCachKm(p.lat!, p.lng!, t.tamLat, t.tamLng);
      expect(km, lessThanOrEqualTo(t.banKinhKm), reason: '${p.name}: $km km');
    }
  });
}
