/// Các luật kiểm tra thuần (không gọi mạng): giấy phép, loại hình, độ tin cậy.
library;

import 'so_khop_ten.dart';

/// Giấy phép tự do được phép dùng lại (có ghi công nếu cần).
bool giayPhepTuDo(String? tenGiayPhep) {
  if (tenGiayPhep == null) return false;
  final g = chuanHoa(tenGiayPhep);
  // CC BY-NC / BY-ND không phải giấy phép tự do.
  if (RegExp(r'\b(nc|nd|non commercial|noncommercial)\b').hasMatch(g)) {
    return false;
  }
  return RegExp(
    r'^(cc ?by|cc ?0|cc zero|public domain|pd|gfdl|fal|free art|attribution|'
    r'copyrighted free use|no restrictions)',
  ).hasMatch(g);
}

/// Giấy phép có bắt buộc ghi tác giả không (CC0/PD thì không).
bool canGhiCong(String? tenGiayPhep) {
  final g = chuanHoa(tenGiayPhep ?? '');
  return !(g.startsWith('cc0') || g.startsWith('cc 0') ||
      g.startsWith('public domain') || g.startsWith('pd') ||
      g.contains('no restrictions'));
}

/// Từ khoá (đã chuẩn hoá, vi + en) trong nhãn P31 hợp với từng loại hình.
const Map<String, List<String>> tuKhoaLoaiHinh = {
  'bien-dao': [
    'beach', 'bai bien', 'bai tam', 'island', 'dao', 'bay', 'vinh', 'archipelago',
    'cape', 'mui', 'coast', 'lagoon', 'dam', 'peninsula', 'ban dao', 'sea', 'bien',
    'headland', 'sand dune', 'doi cat', 'marine', 'resort town',
  ],
  'nui-rung': [
    'mountain', 'nui', 'peak', 'dinh', 'pass', 'deo', 'plateau', 'cao nguyen',
    'hill', 'doi', 'forest', 'rung', 'valley', 'thung lung', 'national park',
    'vuon quoc gia', 'range', 'day nui', 'hill station', 'summit', 'massif',
  ],
  'thien-nhien': [
    'cave', 'hang', 'dong', 'waterfall', 'thac', 'lake', 'ho', 'river', 'song',
    'nature reserve', 'khu bao ton', 'national park', 'vuon quoc gia', 'geopark',
    'cong vien dia chat', 'rock', 'landscape', 'danh thang', 'terrace',
    'ruong bac thang', 'plateau', 'cao nguyen', 'valley', 'tea', 'che',
    'mountain', 'nui', 'protected area', 'karst', 'natural', 'island', 'dao',
    'beach', 'pass', 'deo', 'dune', 'doi cat', 'reservoir',
  ],
  'di-tich-lich-su': [
    'monument', 'di tich', 'historic', 'battlefield', 'chien truong', 'citadel',
    'thanh', 'fort', 'palace', 'cung', 'mausoleum', 'lang', 'tomb', 'museum',
    'bao tang', 'archaeological', 'khao co', 'tunnel', 'dia dao', 'heritage',
    'di san', 'memorial', 'tuong niem', 'building', 'house', 'nha', 'prison',
    'nha tu', 'imperial', 'hoang thanh', 'relic', 'cemetery', 'nghia trang',
    'war', 'chien', 'site', 'temple', 'den',
  ],
  'tam-linh': [
    'pagoda', 'chua', 'temple', 'den', 'dinh', 'mieu', 'church', 'nha tho',
    'cathedral', 'shrine', 'buddhist', 'phat', 'tower', 'thap', 'hindu',
    'sanctuary', 'thanh dia', 'monastery', 'tu vien', 'cao dai', 'holy see',
    'toa thanh', 'religious', 'ton giao', 'basilica', 'mosque', 'place of worship',
    'thien vien', 'statue', 'tuong',
  ],
  'van-hoa': [
    'old town', 'pho co', 'village', 'lang', 'market', 'cho', 'craft', 'lang nghe',
    'temple of literature', 'van mieu', 'cultural', 'van hoa', 'heritage', 'di san',
    'museum', 'bao tang', 'historic district', 'citadel', 'palace', 'quarter',
    'street', 'pho', 'town', 'city', 'thanh pho', 'urban', 'building', 'theatre',
    'nha hat', 'painting', 'tranh', 'floating market', 'cho noi',
  ],
  'sinh-thai': [
    'national park', 'vuon quoc gia', 'nature reserve', 'khu bao ton', 'forest',
    'rung', 'wetland', 'dat ngap nuoc', 'mangrove', 'ngap man', 'biosphere',
    'sinh quyen', 'island', 'con', 'river island', 'eco', 'sinh thai',
    'protected area', 'bird', 'chim', 'lake', 'ho', 'park', 'cong vien',
  ],
  'vui-choi-giai-tri': [
    'amusement park', 'cong vien giai tri', 'theme park', 'resort',
    'khu nghi duong', 'water park', 'cable car', 'cap treo', 'tourist attraction',
    'diem du lich', 'khu du lich', 'entertainment', 'giai tri', 'park',
    'cong vien', 'hill station',
  ],
};

/// Nhãn P31 chung chung, hợp với mọi loại hình.
const List<String> tuKhoaChung = [
  'tourist attraction', 'diem du lich', 'khu du lich', 'tourist destination',
  'heritage site', 'world heritage', 'di san the gioi',
  'special national monument', 'di tich quoc gia',
];

/// Nhãn P31 chỉ thực thể bao trùm (thành phố, tỉnh, huyện, xã...). Khớp vào
/// loại này khi tên không trùng hẳn thường là khớp nhầm sang nơi bao quanh.
const List<String> tuKhoaDonViHanhChinh = [
  'city', 'thanh pho', 'province', 'tinh', 'district', 'huyen', 'quan',
  'commune', 'xa', 'ward', 'phuong', 'township', 'thi tran', 'thi xa',
  'municipality', 'town of vietnam', 'special zone', 'dac khu',
  'administrative', 'hanh chinh',
];

bool _coTu(String nhan, String tu) =>
    RegExp('(^| )${RegExp.escape(tu)}( |\$)').hasMatch(nhan);

/// `null`: không có P31 để xét; `true`: hợp; `false`: không hợp.
bool? loaiHinhHop(String categoryId, List<String> nhanP31) {
  if (nhanP31.isEmpty) return null;
  final tu = tuKhoaLoaiHinh[categoryId];
  if (tu == null) return null;
  for (final n in nhanP31.map(chuanHoa)) {
    for (final t in [...tu, ...tuKhoaChung]) {
      if (_coTu(n, t)) return true;
    }
  }
  return false;
}

/// Thực thể có phải đơn vị hành chính / khu dân cư không (theo nhãn P31).
bool laDonViHanhChinh(List<String> nhanP31) {
  for (final n in nhanP31.map(chuanHoa)) {
    for (final t in tuKhoaDonViHanhChinh) {
      if (_coTu(n, t)) return true;
    }
  }
  return false;
}

/// Rút gọn tóm tắt Wikipedia còn tối đa [toiDa] ký tự, cắt ở cuối câu.
/// Chỉ để người duyệt tham khảo, không đưa nguyên văn vào app.
String rutGon(String s, {int toiDa = 320}) {
  final t = s.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (t.length <= toiDa) return t;
  final cat = t.substring(0, toiDa);
  final cuoiCau = cat.lastIndexOf(RegExp(r'[.!?]\s'));
  if (cuoiCau > toiDa ~/ 3) return cat.substring(0, cuoiCau + 1);
  final cach = cat.lastIndexOf(' ');
  return '${cat.substring(0, cach > 0 ? cach : toiDa)}…';
}

/// Mức tin cậy của kết quả khớp.
enum DoTinCay { cao, trungBinh, thap, khongTimThay }

String tenDoTinCay(DoTinCay d) => switch (d) {
      DoTinCay.cao => 'cao',
      DoTinCay.trungBinh => 'trung_binh',
      DoTinCay.thap => 'thap',
      DoTinCay.khongTimThay => 'khong_tim_thay',
    };

/// Dữ kiện để xếp độ tin cậy.
class DuKien {
  DuKien({
    required this.tongDiem,
    required this.diemTen,
    required this.lechKm,
    required this.tinhKhop,
    required this.loaiHinhHop,
    required this.trungTenHan,
    required this.laDonViHanhChinh,
    required this.nhieuKetQua,
    required this.trongVietNam,
  });

  final double tongDiem;
  final double diemTen;

  /// Lệch so với toạ độ hiện có; `null` nếu Wikidata không có toạ độ.
  final double? lechKm;

  /// `null`: không xác định được tỉnh từ Wikidata.
  final bool? tinhKhop;

  /// `null`: không có P31.
  final bool? loaiHinhHop;
  final bool trungTenHan;
  final bool laDonViHanhChinh;
  final bool nhieuKetQua;
  final bool trongVietNam;
}

/// Ngưỡng điểm tối thiểu để coi là có ứng viên.
const nguongCoUngVien = 0.45;

DoTinCay xepDoTinCay(DuKien d) {
  if (d.tongDiem < nguongCoUngVien) return DoTinCay.khongTimThay;
  // Dấu hiệu khớp sai rõ ràng.
  if (!d.trongVietNam ||
      d.tinhKhop == false ||
      (d.lechKm != null && d.lechKm! > 30) ||
      d.tongDiem < 0.6) {
    return DoTinCay.thap;
  }
  // Khớp vào thành phố/huyện bao quanh khi tên không trùng hẳn.
  final khopNhamNoiBaoQuanh = d.laDonViHanhChinh && !d.trungTenHan;
  final loaiHinhLech = d.loaiHinhHop == false && !d.trungTenHan;
  if (d.tongDiem >= 0.75 &&
      d.diemTen >= 0.85 &&
      d.lechKm != null &&
      d.lechKm! <= 10 &&
      d.tinhKhop == true &&
      !khopNhamNoiBaoQuanh &&
      !loaiHinhLech &&
      !d.nhieuKetQua) {
    return DoTinCay.cao;
  }
  return DoTinCay.trungBinh;
}

/// Một dòng ghi công ảnh trong `docs/07-nguon-anh.md`.
class GhiCongCu {
  GhiCongCu({
    required this.id,
    required this.tenFile,
    required this.sourceUrl,
    required this.author,
    required this.license,
  });

  final String id;
  final String tenFile;
  final String sourceUrl;
  final String author;
  final String license;
}

/// Đọc bảng ghi công ảnh hiện có (Markdown):
/// `| Id | Địa danh | [tệp](url) | Tác giả | Giấy phép |`.
Map<String, GhiCongCu> docBangNguonAnh(String markdown) {
  final kq = <String, GhiCongCu>{};
  final link = RegExp(r'^\[(.*)\]\((\S+)\)$');
  for (final dong in markdown.split('\n')) {
    final d = dong.trim();
    if (!d.startsWith('|')) continue;
    final o = d.substring(1, d.endsWith('|') ? d.length - 1 : d.length)
        .split(' | ')
        .map((e) => e.trim())
        .toList();
    if (o.length < 5 || int.tryParse(o[0]) == null) continue;
    final f = link.firstMatch(o[2]);
    final g = link.firstMatch(o[4]);
    kq[o[0]] = GhiCongCu(
      id: o[0],
      tenFile: f?.group(1) ?? o[2],
      sourceUrl: f?.group(2) ?? '',
      author: o[3],
      license: g?.group(1) ?? o[4],
    );
  }
  return kq;
}
