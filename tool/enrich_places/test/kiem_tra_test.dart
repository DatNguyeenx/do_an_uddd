import 'package:flutter_test/flutter_test.dart';

import '../src/kiem_tra.dart';
import '../src/may_khach.dart';

DuKien _dk({
  double tongDiem = 0.95,
  double diemTen = 1,
  double? lechKm = 1,
  bool? tinhKhop = true,
  bool? loaiHinhHop = true,
  bool trungTenHan = true,
  bool laDonViHanhChinh = false,
  bool nhieuKetQua = false,
  bool trongVietNam = true,
}) =>
    DuKien(
      tongDiem: tongDiem,
      diemTen: diemTen,
      lechKm: lechKm,
      tinhKhop: tinhKhop,
      loaiHinhHop: loaiHinhHop,
      trungTenHan: trungTenHan,
      laDonViHanhChinh: laDonViHanhChinh,
      nhieuKetQua: nhieuKetQua,
      trongVietNam: trongVietNam,
    );

void main() {
  group('giấy phép', () {
    test('giấy phép tự do', () {
      for (final g in ['CC BY-SA 4.0', 'CC BY 2.0', 'CC0', 'Public domain',
          'CC-BY-SA-3.0', 'GFDL', 'PD-self', 'Attribution']) {
        expect(giayPhepTuDo(g), isTrue, reason: g);
      }
    });

    test('giấy phép không tự do hoặc thiếu', () {
      for (final g in [null, '', 'CC BY-NC 2.0', 'CC BY-NC-SA 4.0',
          'CC BY-ND 4.0', 'All rights reserved', 'Fair use']) {
        expect(giayPhepTuDo(g), isFalse, reason: '$g');
      }
    });

    test('CC0/PD không bắt buộc ghi công, CC BY thì có', () {
      expect(canGhiCong('CC0'), isFalse);
      expect(canGhiCong('Public domain'), isFalse);
      expect(canGhiCong('CC BY-SA 4.0'), isTrue);
    });
  });

  group('loại hình', () {
    test('P31 hợp loại hình', () {
      expect(loaiHinhHop('bien-dao', ['vịnh', 'bay']), isTrue);
      expect(loaiHinhHop('tam-linh', ['chùa', 'Buddhist temple']), isTrue);
      expect(loaiHinhHop('di-tich-lich-su', ['citadel']), isTrue);
      expect(loaiHinhHop('thien-nhien', ['waterfall']), isTrue);
      expect(loaiHinhHop('nui-rung', ['tourist attraction']), isTrue);
    });

    test('P31 không hợp hoặc không có', () {
      expect(loaiHinhHop('bien-dao', ['Buddhist temple']), isFalse);
      expect(loaiHinhHop('tam-linh', ['waterfall']), isFalse);
      expect(loaiHinhHop('bien-dao', []), isNull);
      expect(loaiHinhHop('khong-co', ['bay']), isNull);
    });

    test('khớp theo từ nguyên, không khớp một phần từ', () {
      // "ho" (hồ) không được khớp vào "hotel".
      expect(loaiHinhHop('thien-nhien', ['hotel']), isFalse);
    });

    test('nhận ra đơn vị hành chính / khu dân cư', () {
      expect(laDonViHanhChinh(['thành phố thuộc tỉnh của Việt Nam']), isTrue);
      expect(laDonViHanhChinh(['district of Vietnam']), isTrue);
      expect(laDonViHanhChinh(['vịnh', 'bay']), isFalse);
    });
  });

  group('độ tin cậy', () {
    test('đủ điều kiện thì cao', () {
      expect(xepDoTinCay(_dk()), DoTinCay.cao);
    });

    test('không tìm thấy khi điểm quá thấp', () {
      expect(xepDoTinCay(_dk(tongDiem: 0.3)), DoTinCay.khongTimThay);
    });

    test('dấu hiệu sai rõ ràng thì thấp', () {
      expect(xepDoTinCay(_dk(tinhKhop: false)), DoTinCay.thap);
      expect(xepDoTinCay(_dk(lechKm: 80)), DoTinCay.thap);
      expect(xepDoTinCay(_dk(trongVietNam: false)), DoTinCay.thap);
      expect(xepDoTinCay(_dk(tongDiem: 0.55)), DoTinCay.thap);
    });

    test('các trường hợp cần người xem thì trung bình', () {
      expect(xepDoTinCay(_dk(nhieuKetQua: true)), DoTinCay.trungBinh);
      expect(xepDoTinCay(_dk(lechKm: null)), DoTinCay.trungBinh);
      expect(xepDoTinCay(_dk(lechKm: 20)), DoTinCay.trungBinh);
      expect(xepDoTinCay(_dk(tinhKhop: null)), DoTinCay.trungBinh);
      expect(xepDoTinCay(_dk(diemTen: 0.8, trungTenHan: false)),
          DoTinCay.trungBinh);
      expect(
          xepDoTinCay(_dk(laDonViHanhChinh: true, trungTenHan: false,
              loaiHinhHop: false)),
          DoTinCay.trungBinh);
    });

    test('tên trùng hẳn thì không bị hạ vì P31 là thành phố', () {
      // "Đà Lạt" là thành phố, loại hình app là Núi rừng: vẫn đúng thực thể.
      expect(
          xepDoTinCay(_dk(laDonViHanhChinh: true, loaiHinhHop: false)),
          DoTinCay.cao);
    });
  });

  test('rút gọn tóm tắt ở cuối câu', () {
    final dai = '${'Câu thứ nhất khá dài. ' * 20}Hết.';
    final r = rutGon(dai, toiDa: 100);
    expect(r.length, lessThanOrEqualTo(100));
    expect(r.endsWith('.'), isTrue);
    expect(rutGon('Ngắn.'), 'Ngắn.');
  });

  test('đọc bảng nguồn ảnh Markdown', () {
    const md = '''
| Id | Địa danh | Tệp trên Commons | Tác giả | Giấy phép |
|---|---|---|---|---|
| 1 | Vịnh Hạ Long | [Vịnh Hạ Long - NKS.jpg](https://commons.wikimedia.org/wiki/File:V%E1%BB%8Bnh.jpg) | NKSTTSSHNVN | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0) |
| 8 | Núi Mẫu Sơn | [Mau Son.JPG](https://commons.wikimedia.org/wiki/File:Mau_Son.JPG) | Viethavvh | Public domain |
''';
    final m = docBangNguonAnh(md);
    expect(m.keys, ['1', '8']);
    expect(m['1']!.tenFile, 'Vịnh Hạ Long - NKS.jpg');
    expect(m['1']!.license, 'CC BY-SA 4.0');
    expect(m['8']!.license, 'Public domain');
    expect(m['8']!.author, 'Viethavvh');
  });

  test('băm khoá cache ổn định, khác nhau theo URL', () {
    expect(bam('a'), bam('a'));
    expect(bam('a'), isNot(bam('b')));
    // Dart không có int 64 bit không dấu nên có thể có dấu '-' ở đầu;
    // vẫn là tên file hợp lệ.
    expect(RegExp(r'^-?[0-9a-f]{1,16}$').hasMatch(bam('x')), isTrue);
  });
}
