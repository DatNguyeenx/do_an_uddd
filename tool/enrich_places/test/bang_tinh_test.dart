import 'package:do_an/data/places_data.dart';
import 'package:do_an/data/taxonomy_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../src/bang_tinh.dart';

void main() {
  final bang = BangTinh.docFile();

  test('có đúng 34 tỉnh mới và 63 tỉnh cũ, không trùng', () {
    expect(bang.tinhMoi.length, 34);
    final cu = bang.tatCaTinhCu.map(BangTinh.khoaTen).toList();
    expect(cu.length, 63);
    expect(cu.toSet().length, 63);
  });

  test('id và tên tỉnh mới khớp taxonomy_data của app', () {
    final app = {for (final p in sampleProvinces) p.id: p.name};
    expect(bang.tinhMoi.map((t) => t.id).toSet(), app.keys.toSet());
    for (final t in bang.tinhMoi) {
      expect(t.ten, app[t.id], reason: t.id);
    }
  });

  test('chuyển tỉnh cũ đã sáp nhập', () {
    final cases = {
      'Hà Giang': 'tuyen-quang',
      'Tỉnh Quảng Nam': 'da-nang',
      'Thừa Thiên Huế': 'hue',
      'Bà Rịa - Vũng Tàu': 'tp-ho-chi-minh',
      'Bà Rịa–Vũng Tàu': 'tp-ho-chi-minh',
      'Kiên Giang': 'an-giang',
      'Bình Thuận': 'lam-dong',
      'Đắk Nông': 'lam-dong',
      'Kon Tum': 'quang-ngai',
      'Phú Yên': 'dak-lak',
      'Bình Định': 'gia-lai',
      'Quảng Bình': 'quang-tri',
      'Hòa Bình': 'phu-tho',
      'Hoà Bình': 'phu-tho',
      'Vĩnh Phúc': 'phu-tho',
      'Nam Định': 'ninh-binh',
      'Hải Dương': 'hai-phong',
      'Thái Bình': 'hung-yen',
      'Bắc Giang': 'bac-ninh',
      'Bắc Kạn': 'thai-nguyen',
      'Yên Bái': 'lao-cai',
      'Bến Tre': 'vinh-long',
      'Trà Vinh': 'vinh-long',
      'Sóc Trăng': 'can-tho',
      'Hậu Giang': 'can-tho',
      'Tiền Giang': 'dong-thap',
      'Long An': 'tay-ninh',
      'Bình Phước': 'dong-nai',
      'Bình Dương': 'tp-ho-chi-minh',
      'Bạc Liêu': 'ca-mau',
      'Ninh Thuận': 'khanh-hoa',
    };
    for (final e in cases.entries) {
      final r = bang.tra(e.key);
      expect(r?.tinh.id, e.value, reason: e.key);
      expect(r!.laTinhCu, isTrue, reason: e.key);
    }
  });

  test('tỉnh giữ tên không bị coi là tỉnh cũ', () {
    for (final ten in ['Hà Nội', 'Thành phố Hà Nội', 'Tỉnh Lạng Sơn', 'Huế',
        'Thành phố Hồ Chí Minh', 'TP. Hồ Chí Minh', 'Đà Nẵng', 'Cần Thơ']) {
      final r = bang.tra(ten);
      expect(r, isNotNull, reason: ten);
      expect(r!.laTinhCu, isFalse, reason: ten);
    }
  });

  test('nhãn tiếng Anh, không dấu', () {
    expect(bang.tra('Ho Chi Minh City')?.tinh.id, 'tp-ho-chi-minh');
    expect(bang.tra('Hanoi')?.tinh.id, 'ha-noi');
    expect(bang.tra('Quang Nam Province')?.tinh.id, 'da-nang');
    expect(bang.tra('Thua Thien Hue')?.tinh.id, 'hue');
    expect(bang.tra('Dak Lak')?.tinh.id, 'dak-lak');
  });

  test('tên không phải tỉnh thì trả null', () {
    expect(bang.tra('Việt Nam'), isNull);
    expect(bang.tra('Quận Hoàn Kiếm'), isNull);
    expect(bang.tra('Sa Pa'), isNull);
  });

  test('mọi địa danh mẫu gán tỉnh có trong bảng', () {
    for (final p in samplePlaces) {
      expect(bang.tra(p.location), isNotNull, reason: p.name);
    }
  });
}
