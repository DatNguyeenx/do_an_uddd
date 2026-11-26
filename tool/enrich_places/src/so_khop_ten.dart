/// So khớp tên tiếng Việt: bỏ dấu, chuẩn hoá khoảng trắng, đo độ giống nhau.
library;

import 'dart:math' as math;

const _nguon =
    'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
const _dich =
    'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

final Map<String, String> _bangBoDau = {
  for (var i = 0; i < _nguon.length; i++) _nguon[i]: _dich[i],
};

/// Chữ thường, bỏ dấu tiếng Việt (cả dạng dấu tách rời), thay mọi ký tự
/// không phải chữ/số bằng khoảng trắng, gộp khoảng trắng.
String chuanHoa(String s) {
  final thuong = s.toLowerCase();
  final b = StringBuffer();
  for (final r in thuong.runes) {
    // Dấu kết hợp (NFD) U+0300..U+036F: bỏ.
    if (r >= 0x300 && r <= 0x36f) continue;
    final c = String.fromCharCode(r);
    final d = _bangBoDau[c] ?? c;
    final cu = d.codeUnitAt(0);
    final laChuSo = (cu >= 0x30 && cu <= 0x39) || (cu >= 0x61 && cu <= 0x7a);
    b.write(laChuSo ? d : ' ');
  }
  return b.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}

/// Các tiền tố chung (đã chuẩn hoá) chỉ loại hình, bỏ đi để lấy "phần lõi"
/// của tên. Sắp xếp dài trước để khớp cụm dài nhất.
const List<String> tienToChung = [
  'quan the danh thang',
  'khu di tich lich su',
  'khu du lich sinh thai',
  'vuon quoc gia',
  'khu bao ton',
  'khu du lich',
  'khu di tich',
  'ruong bac thang',
  'thung lung',
  'cao nguyen da',
  'cao nguyen',
  'quan dao',
  'quan the',
  'thanh dia',
  'nha tho da',
  'nha tho',
  'bao tang',
  'di tich',
  'pho co',
  'cho noi',
  'rung tram',
  'thanh pho',
  'doi che',
  'lang tranh',
  'thanh co',
  'co do',
  'toa thanh',
  'bien',
  'dao',
  'bai',
  'vinh',
  'chua',
  'nui',
  'thac',
  'deo',
  'dong',
  'hang',
  'lang',
  'den',
  'dinh',
  'ho',
  'tp',
];

/// Bỏ một tiền tố chung ở đầu tên (đã chuẩn hoá). Chỉ bỏ khi phần còn lại
/// có ít nhất 2 từ, để "Mũi Né", "Chùa Dơi" không bị rút còn một âm tiết.
String loiTen(String daChuanHoa) {
  for (final t in tienToChung) {
    if (daChuanHoa.startsWith('$t ')) {
      final con = daChuanHoa.substring(t.length + 1);
      if (con.split(' ').length >= 2) return con;
      return daChuanHoa;
    }
  }
  return daChuanHoa;
}

/// Tách tên ghép kiểu "Tam Cốc - Bích Động", "Biển Vũng Tàu - Tượng Chúa..."
/// thành các vế (bản gốc, chưa chuẩn hoá).
List<String> cacVe(String ten) => ten
    .split(RegExp(r'\s+[-–—]\s+'))
    .map((e) => e.trim())
    .where((e) => e.isNotEmpty)
    .toList();

int _levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var truoc = List<int>.generate(b.length + 1, (i) => i);
  var nay = List<int>.filled(b.length + 1, 0);
  for (var i = 1; i <= a.length; i++) {
    nay[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final chiPhi = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      nay[j] = math.min(
        math.min(nay[j - 1] + 1, truoc[j] + 1),
        truoc[j - 1] + chiPhi,
      );
    }
    final t = truoc;
    truoc = nay;
    nay = t;
  }
  return truoc[b.length];
}

/// Độ giống theo ký tự (1 - Levenshtein / độ dài lớn hơn).
double giongKyTu(String a, String b) {
  final dai = math.max(a.length, b.length);
  if (dai == 0) return 1;
  return 1 - _levenshtein(a, b) / dai;
}

/// Hệ số Dice trên tập từ.
double giongTu(String a, String b) {
  final ta = a.split(' ').where((e) => e.isNotEmpty).toSet();
  final tb = b.split(' ').where((e) => e.isNotEmpty).toSet();
  if (ta.isEmpty && tb.isEmpty) return 1;
  if (ta.isEmpty || tb.isEmpty) return 0;
  final chung = ta.intersection(tb).length;
  return 2 * chung / (ta.length + tb.length);
}

/// Điểm giống nhau 0..1 giữa tên địa danh và một nhãn trên Wikidata.
///
/// - So nguyên tên (sau chuẩn hoá): lấy max của điểm theo ký tự và theo từ.
/// - So phần lõi (bỏ tiền tố chung): nhân 0,9 vì có thể khớp nhầm sang
///   thực thể bao quanh (vd. "Biển Nha Trang" ↔ thành phố "Nha Trang").
/// - Tên ghép nhiều vế: so từng vế, nhân 0,85.
double diemTen(String tenDiaDanh, String nhan) {
  final a = chuanHoa(tenDiaDanh);
  final b = chuanHoa(nhan);
  if (a.isEmpty || b.isEmpty) return 0;
  if (a == b) return 1;
  double diem(String x, String y) =>
      math.max(giongKyTu(x, y), giongTu(x, y));
  var tot = diem(a, b);
  final la = loiTen(a), lb = loiTen(b);
  if (la != a || lb != b) {
    tot = math.max(tot, 0.9 * diem(la, lb));
  }
  final ve = cacVe(tenDiaDanh);
  if (ve.length > 1) {
    for (final v in ve) {
      final cv = chuanHoa(v);
      tot = math.max(tot, 0.85 * math.max(diem(cv, b), diem(loiTen(cv), lb)));
    }
  }
  return tot;
}

/// Tên có khớp tuyệt đối với nhãn không (sau chuẩn hoá).
bool trungTen(String a, String b) => chuanHoa(a) == chuanHoa(b);

/// Các cụm nên đem đi tìm: tên đầy đủ, phần lõi, từng vế của tên ghép.
List<String> tuKhoaTimKiem(String ten) {
  final ds = <String>[ten];
  final ve = cacVe(ten);
  if (ve.length > 1) ds.addAll(ve);
  // Phần lõi: cắt trên bản gốc theo số từ của tiền tố đã bỏ.
  for (final v in ve.isEmpty ? [ten] : ve) {
    final c = chuanHoa(v);
    final l = loiTen(c);
    if (l != c) {
      final soTuBo = c.split(' ').length - l.split(' ').length;
      final tu = v.split(RegExp(r'\s+'));
      if (tu.length > soTuBo) ds.add(tu.sublist(soTuBo).join(' '));
    }
  }
  final daCo = <String>{};
  return [
    for (final d in ds)
      if (daCo.add(chuanHoa(d))) d,
  ];
}
