/// Bảng tóm tắt Markdown để người dùng duyệt nhanh.
library;

import 'lam_giau.dart';

String _o(Object? s) =>
    (s ?? '').toString().replaceAll('|', '\\|').replaceAll('\n', ' ');

const _nhanDoTinCay = {
  'cao': 'Cao',
  'trung_binh': 'Trung bình',
  'thap': 'Thấp',
  'khong_tim_thay': 'Không tìm thấy',
  'loi_mang': 'Lỗi mạng (chạy lại)',
  'loi_cong_cu': 'Lỗi công cụ',
};

/// Mã cảnh báo chỉ mang tính thông tin, không cần người xem.
const maThongTin = {'WIKIDATA_GHI_TINH_CU', 'KHONG_CO_BAI_VIWIKI'};

String taoBaoCao(List<Map<String, dynamic>> ketQua, {required String thoiDiem}) {
  final b = StringBuffer();
  final dem = <String, int>{};
  final demCanhBao = <String, int>{};
  var coToaDo = 0, coAnh = 0, coWeb = 0, coWiki = 0, anhTuDo = 0;
  for (final k in ketQua) {
    dem.update(k['doTinCay'] as String, (v) => v + 1, ifAbsent: () => 1);
    for (final c in (k['canhBao'] as List).cast<Map>()) {
      demCanhBao.update(c['ma'] as String, (v) => v + 1, ifAbsent: () => 1);
    }
    final t = k['truong'] as Map;
    if ((t['lat'] as Map)['deXuat'] != null) coToaDo++;
    final img = t['imageCredits'] as Map;
    if (img['deXuat'] != null) coAnh++;
    if ((img['kiemTra'] as Map?)?['giayPhepTuDo'] == true &&
        (img['kiemTra'] as Map?)?['moDuoc'] == true) {
      anhTuDo++;
    }
    if ((t['website'] as Map)['deXuat'] != null) coWeb++;
    if (((t['sourceUrl'] as Map)['deXuat'] as String?)?.contains('wikipedia') ??
        false) {
      coWiki++;
    }
  }

  b.writeln('# Kết quả đối chiếu địa danh với Wikidata / Wikipedia');
  b.writeln();
  b.writeln('Tạo lúc $thoiDiem bằng `tool/enrich_places`. Chi tiết từng trường '
      '(giá trị cũ, đề xuất, nguồn, cảnh báo) ở `ket_qua.json`.');
  b.writeln();
  b.writeln('Nguồn: Wikidata (CC0), Wikipedia tiếng Việt (CC BY-SA 4.0, chỉ '
      'dùng làm tham khảo, phải viết lại), ảnh Wikimedia Commons (giấy phép '
      'theo từng tệp).');
  b.writeln();
  b.writeln('## Tổng quan');
  b.writeln();
  b.writeln('| Độ tin cậy | Số địa danh |');
  b.writeln('|---|---|');
  for (final e in _nhanDoTinCay.entries) {
    b.writeln('| ${e.value} | ${dem[e.key] ?? 0} |');
  }
  b.writeln('| **Tổng** | **${ketQua.length}** |');
  b.writeln();
  b.writeln('Có đề xuất: toạ độ $coToaDo · ảnh $coAnh (mở được và giấy phép tự '
      'do: $anhTuDo) · website $coWeb · bài Wikipedia tiếng Việt $coWiki.');
  b.writeln();
  b.writeln('**Cao** = tên khớp, toạ độ lệch ≤ 10 km, tỉnh khớp, loại hình hợp, '
      'không có ứng viên sát điểm. Các mức khác cần người xem.');
  b.writeln();
  b.writeln('## Cảnh báo hay gặp');
  b.writeln();
  b.writeln('| Mã | Ý nghĩa | Số lần |');
  b.writeln('|---|---|---|');
  final ds = demCanhBao.entries.toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  for (final e in ds) {
    final tt = maThongTin.contains(e.key) ? ' _(thông tin)_' : '';
    b.writeln('| `${e.key}` | ${moTaCanhBao[e.key] ?? ''}$tt | ${e.value} |');
  }
  b.writeln();

  void bang(String tieuDe, bool Function(Map<String, dynamic>) loc) {
    final dong = ketQua.where(loc).toList();
    b.writeln('## $tieuDe (${dong.length})');
    b.writeln();
    if (dong.isEmpty) {
      b.writeln('_Không có._');
      b.writeln();
      return;
    }
    b.writeln('| Id | Địa danh | Tin cậy | Wikidata | Lệch (km) | Tỉnh app → Wikidata | Ảnh | Website | Cảnh báo |');
    b.writeln('|---|---|---|---|---|---|---|---|---|');
    for (final k in dong) {
      final t = k['truong'] as Map;
      final wd = k['wikidata'] as Map?;
      final lat = t['lat'] as Map;
      final tinh = t['provinceId'] as Map;
      final img = t['imageCredits'] as Map;
      final kt = img['kiemTra'] as Map?;
      final anh = img['deXuat'] == null
          ? '—'
          : '${kt?['moDuoc'] == true ? '✓' : '✗ lỗi'} ${_o(((img['deXuat'] as List).first as Map)['license'])}';
      final web = (t['website'] as Map)['deXuat'] as String?;
      final canhBao = (k['canhBao'] as List)
          .cast<Map>()
          .map((c) => c['ma'] as String)
          .where((m) => !maThongTin.contains(m))
          .join(', ');
      final tinhWd = tinh['deXuat'] ?? '?';
      final tinhO = tinhWd == tinh['cu'] ? '${tinh['cu']} ✓' : '${tinh['cu']} → **$tinhWd**';
      b.writeln('| ${k['id']} | ${_o(k['name'])} | ${_nhanDoTinCay[k['doTinCay']]} '
          '(${k['diem']}) | ${wd == null ? '—' : '[${wd['qid']}](${wd['url']}) ${_o(wd['nhan'])}'} '
          '| ${lat['lechKm'] ?? '—'} | $tinhO | $anh | ${web == null ? '—' : '[link]($web)'} '
          '| ${canhBao.isEmpty ? '' : '`${canhBao.replaceAll(', ', '` `')}`'} |');
    }
    b.writeln();
  }

  bang('Cần người xem', (k) => k['doTinCay'] != 'cao');
  bang('Khớp chắc chắn', (k) => k['doTinCay'] == 'cao');
  return b.toString();
}
