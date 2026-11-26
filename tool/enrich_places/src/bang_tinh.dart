/// Bảng chuyển tỉnh/thành cũ (63) sang mới (34), đọc từ
/// `data/tinh_cu_sang_moi.json`.
library;

import 'dart:convert';
import 'dart:io';

import 'so_khop_ten.dart';

class TinhMoi {
  TinhMoi({
    required this.id,
    required this.ten,
    required this.tamLat,
    required this.tamLng,
    required this.banKinhKm,
    required this.tinhCu,
  });

  final String id;
  final String ten;
  final double tamLat;
  final double tamLng;
  final double banKinhKm;
  final List<String> tinhCu;
}

/// Kết quả tra một tên đơn vị hành chính.
class KetQuaTra {
  KetQuaTra(this.tinh, {required this.laTinhCu});

  final TinhMoi tinh;

  /// `true` nếu tên là tỉnh cũ đã bị sáp nhập vào tỉnh khác tên.
  final bool laTinhCu;
}

class BangTinh {
  BangTinh._(this.tinhMoi, this._theoTen, this._tinhCuDaSapNhap);

  final List<TinhMoi> tinhMoi;
  final Map<String, TinhMoi> _theoTen;
  final Set<String> _tinhCuDaSapNhap;

  static const duongDanMacDinh = 'tool/enrich_places/data/tinh_cu_sang_moi.json';

  factory BangTinh.docFile([String duongDan = duongDanMacDinh]) =>
      BangTinh.tuJson(File(duongDan).readAsStringSync());

  factory BangTinh.tuJson(String noiDung) {
    final m = jsonDecode(noiDung) as Map<String, dynamic>;
    final ds = <TinhMoi>[];
    final theoTen = <String, TinhMoi>{};
    final daSapNhap = <String>{};
    void them(String ten, TinhMoi t) {
      final k = khoaTen(ten);
      final cu = theoTen[k];
      if (cu != null && cu.id != t.id) {
        throw FormatException('Tên "$ten" trỏ tới hai tỉnh: ${cu.id}, ${t.id}');
      }
      theoTen[k] = t;
    }

    for (final e in (m['tinhMoi'] as List).cast<Map<String, dynamic>>()) {
      final tam = (e['tam'] as List).cast<num>();
      final t = TinhMoi(
        id: e['id'] as String,
        ten: e['ten'] as String,
        tamLat: tam[0].toDouble(),
        tamLng: tam[1].toDouble(),
        banKinhKm: (e['banKinhKm'] as num).toDouble(),
        tinhCu: (e['tinhCu'] as List).cast<String>(),
      );
      ds.add(t);
      them(t.ten, t);
      for (final c in t.tinhCu) {
        them(c, t);
        if (khoaTen(c) != khoaTen(t.ten)) daSapNhap.add(khoaTen(c));
      }
    }
    final theoId = {for (final t in ds) t.id: t};
    final biDanh = (m['biDanh'] as Map?)?.cast<String, String>() ?? {};
    for (final e in biDanh.entries) {
      final t = theoId[e.value];
      if (t == null) throw FormatException('Bí danh "${e.key}" trỏ tới id lạ');
      them(e.key, t);
    }
    return BangTinh._(ds, theoTen, daSapNhap);
  }

  /// Khoá so khớp: chuẩn hoá, bỏ tiền tố hành chính ("tỉnh", "thành phố",
  /// "tp") và hậu tố tiếng Anh ("province", "city").
  static String khoaTen(String ten) {
    var k = chuanHoa(ten);
    for (final t in ['thanh pho ', 'tinh ', 'tp ']) {
      if (k.startsWith(t)) {
        k = k.substring(t.length);
        break;
      }
    }
    for (final h in [' province', ' city', ' municipality']) {
      if (k.endsWith(h)) k = k.substring(0, k.length - h.length);
    }
    return k;
  }

  TinhMoi? theoId(String id) {
    for (final t in tinhMoi) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Tra tên tỉnh/thành (cũ hoặc mới, có/không dấu, có/không tiền tố).
  KetQuaTra? tra(String ten) {
    final k = khoaTen(ten);
    final t = _theoTen[k];
    if (t == null) return null;
    return KetQuaTra(t, laTinhCu: _tinhCuDaSapNhap.contains(k));
  }

  /// Tất cả tên tỉnh cũ (63).
  List<String> get tatCaTinhCu => [for (final t in tinhMoi) ...t.tinhCu];
}
