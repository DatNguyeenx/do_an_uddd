import 'package:flutter_test/flutter_test.dart';

import '../src/so_khop_ten.dart';

void main() {
  group('chuanHoa', () {
    test('bỏ dấu, chữ thường, gộp khoảng trắng', () {
      expect(chuanHoa('  Vịnh   Hạ Long '), 'vinh ha long');
      expect(chuanHoa('Đắk Lắk'), 'dak lak');
      expect(chuanHoa('Văn Miếu - Quốc Tử Giám'), 'van mieu quoc tu giam');
      expect(chuanHoa('Thác Dray Sáp – Gia Long'), 'thac dray sap gia long');
      expect(chuanHoa('TP. Hồ Chí Minh'), 'tp ho chi minh');
    });

    test('dấu dạng tách rời (NFD) cũng bị bỏ', () {
      // "Hoà" viết bằng a + dấu huyền kết hợp U+0300.
      expect(chuanHoa('Hoà Bình'), 'hoa binh');
    });

    test('đủ mọi nguyên âm có dấu', () {
      const tat = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡ'
          'ùúụủũưừứựửữỳýỵỷỹđ';
      final kq = chuanHoa(tat);
      expect(RegExp(r'^[a-z]+$').hasMatch(kq), isTrue, reason: kq);
      expect(chuanHoa(tat.toUpperCase()), kq);
    });
  });

  group('loiTen', () {
    test('bỏ tiền tố loại hình khi còn ≥ 2 từ', () {
      expect(loiTen(chuanHoa('Biển Nha Trang')), 'nha trang');
      expect(loiTen(chuanHoa('Vườn quốc gia Cát Tiên')), 'cat tien');
      expect(loiTen(chuanHoa('Quần thể danh thắng Tràng An')), 'trang an');
      expect(loiTen(chuanHoa('Đảo Phú Quốc')), 'phu quoc');
    });

    test('giữ nguyên tên ngắn', () {
      expect(loiTen(chuanHoa('Mũi Né')), 'mui ne');
      expect(loiTen(chuanHoa('Chùa Dơi')), 'chua doi');
      expect(loiTen(chuanHoa('Đà Lạt')), 'da lat');
    });
  });

  group('diemTen', () {
    test('trùng tuyệt đối = 1, không phân biệt dấu/hoa thường', () {
      expect(diemTen('Hồ Hoàn Kiếm', 'hồ hoàn kiếm'), 1);
      expect(diemTen('Hồ Hoàn Kiếm', 'Ho Hoan Kiem'), 1);
      expect(trungTen('Đà Lạt', 'Da Lat'), isTrue);
    });

    test('chỉ khớp phần lõi thì dưới ngưỡng 0,85 (cần người xem)', () {
      final d = diemTen('Biển Nha Trang', 'Nha Trang');
      expect(d, greaterThanOrEqualTo(0.75));
      expect(d, lessThan(0.85));
      expect(diemTen('Vịnh Hạ Long', 'Vịnh Hạ Long'),
          greaterThan(diemTen('Vịnh Hạ Long', 'Hạ Long')));
    });

    test('cùng chữ khác dấu bị trừ điểm, không tính là trùng hẳn', () {
      expect(diemTen('Đông Hồ', 'đồng hồ'), lessThan(diemTen('Đông Hồ', 'Đông Hồ')));
      expect(trungTen('Đông Hồ', 'đồng hồ'), isFalse);
      expect(trungTen('Đông Hồ', 'Dong Ho'), isTrue);
    });

    test('tên ghép nhiều vế khớp được từng vế', () {
      expect(diemTen('Tam Cốc - Bích Động', 'Tam Cốc'), closeTo(0.8, 0.01));
      expect(diemTen('Côn Sơn - Kiếp Bạc', 'Kiếp Bạc'), closeTo(0.8, 0.01));
    });

    test('tên khác hẳn thì điểm thấp', () {
      expect(diemTen('Chùa Thiên Mụ', 'Lăng Khải Định'), lessThan(0.5));
      expect(diemTen('Hồ Ba Bể', 'Hồ Hoàn Kiếm'), lessThan(0.7));
    });

    test('sai chính tả nhỏ vẫn khớp', () {
      expect(diemTen('Thác Datanla', 'Thác Đatanla'), greaterThan(0.95));
      expect(diemTen('Bà Nà Hills', 'Ba Na Hill'), greaterThan(0.85));
    });

    test('đơn điệu: giống hơn thì điểm cao hơn', () {
      expect(diemTen('Chợ Bến Thành', 'Chợ Bến Thành Sài Gòn'),
          greaterThan(diemTen('Chợ Bến Thành', 'Chợ Bình Tây')));
    });
  });

  test('tuKhoaTimKiem: tên gốc, các vế, phần lõi, không trùng', () {
    expect(tuKhoaTimKiem('Đà Lạt'), ['Đà Lạt']);
    expect(tuKhoaTimKiem('Biển Nha Trang'), ['Biển Nha Trang', 'Nha Trang']);
    expect(tuKhoaTimKiem('Tam Cốc - Bích Động'),
        ['Tam Cốc - Bích Động', 'Tam Cốc', 'Bích Động']);
    expect(tuKhoaTimKiem('Vườn quốc gia Tràm Chim'),
        ['Vườn quốc gia Tràm Chim', 'Tràm Chim']);
  });
}
