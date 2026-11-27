/// Đối chiếu 90 địa danh mẫu với Wikidata / Wikipedia tiếng Việt / Commons
/// và xuất đề xuất cho người duyệt. Chạy từ thư mục gốc dự án:
///
///   dart run tool/enrich_places/bin/enrich_places.dart [tuỳ chọn]
///
/// Tuỳ chọn:
/// ```text
///   --id 1,2,3          chỉ chạy các id này
///   --gioi-han N        chỉ chạy N địa danh đầu
///   --chi-cache         không gọi mạng, chỉ dùng cache (thiếu thì báo lỗi)
///   --nguon-anh <file>  bảng ghi công ảnh hiện có (mặc định docs/07-nguon-anh.md)
///   --out <thư mục>     nơi ghi kết quả (mặc định tool/enrich_places/out)
/// ```
library;

import 'dart:convert';
import 'dart:io';

import 'package:do_an/data/places_data.dart';
import 'package:do_an/data/taxonomy_data.dart';

import '../src/bang_tinh.dart';
import '../src/bao_cao.dart';
import '../src/kiem_tra.dart';
import '../src/lam_giau.dart';
import '../src/may_khach.dart';
import '../src/wikimedia.dart';

const _thuMuc = 'tool/enrich_places';

Future<void> main(List<String> args) async {
  String? lay(String ten) {
    final i = args.indexOf(ten);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  if (!File('pubspec.yaml').existsSync() || !Directory(_thuMuc).existsSync()) {
    stderr.writeln('Hãy chạy từ thư mục gốc dự án (nơi có pubspec.yaml).');
    exitCode = 64;
    return;
  }

  final chiId = lay('--id')?.split(',').map((e) => e.trim()).toSet();
  final gioiHan = int.tryParse(lay('--gioi-han') ?? '');
  final out = lay('--out') ?? '$_thuMuc/out';
  final duongNguonAnh = lay('--nguon-anh') ?? 'docs/07-nguon-anh.md';

  final bang = BangTinh.docFile();
  final idLoai = {for (final c in sampleCategories) c.name: c.id};

  var ds = [
    for (final p in samplePlaces)
      DiaDanh(
        id: p.id,
        ten: p.name,
        tinh: p.location,
        loaiHinh: p.category,
        provinceId: bang.tra(p.location)?.tinh.id,
        categoryId: idLoai[p.category],
        lat: p.lat,
        lng: p.lng,
        moTa: p.description,
        imageUrl: p.imageUrl,
      ),
  ];
  if (chiId != null) ds = ds.where((d) => chiId.contains(d.id)).toList();
  if (gioiHan != null) ds = ds.take(gioiHan).toList();

  var nguonAnh = <String, GhiCongCu>{};
  final fNguonAnh = File(duongNguonAnh);
  if (fNguonAnh.existsSync()) {
    nguonAnh = docBangNguonAnh(fNguonAnh.readAsStringSync());
    stdout.writeln('Đọc ${nguonAnh.length} dòng ghi công ảnh từ $duongNguonAnh');
  } else {
    stdout.writeln('Không thấy $duongNguonAnh, bỏ qua so sánh ảnh cũ.');
  }

  final mk = MayKhach(
    thuMucCache: '$_thuMuc/cache',
    chiDungCache: args.contains('--chi-cache'),
  );
  final lg = LamGiau(Wikimedia(mk), bang, nguonAnhCu: nguonAnh);
  final ketQua = <Map<String, dynamic>>[];
  final batDau = DateTime.now();
  for (final (i, d) in ds.indexed) {
    stdout.write('[${i + 1}/${ds.length}] ${d.id} ${d.ten} … ');
    Map<String, dynamic>? k;
    Object? loi;
    // Bị giới hạn lâu thì nghỉ rồi làm lại địa danh này (phần đã có trong
    // cache không gọi lại), tối đa 3 lần.
    for (var lan = 0; lan < 3 && k == null; lan++) {
      try {
        k = await lg.xuLy(d);
      } on LoiMangTamThoi catch (e) {
        loi = e;
        if (lan < 2) {
          stderr.writeln('  … $e, nghỉ 120s rồi làm lại địa danh này');
          await Future<void>.delayed(const Duration(seconds: 120));
        }
      } catch (e, st) {
        loi = e;
        stderr.writeln('$e\n$st');
        break;
      }
    }
    if (k != null) {
      ketQua.add(k);
      final wd = k['wikidata'] as Map?;
      stdout.writeln('${k['doTinCay']} ${wd?['qid'] ?? ''}');
    } else {
      final e = loi;
      final laMang = e is LoiMangTamThoi;
      stdout.writeln(laMang ? 'LỖI MẠNG' : 'LỖI');
      ketQua.add({
        'id': d.id,
        'name': d.ten,
        // Không ghi "khong_tim_thay": chưa tra được thì không kết luận.
        'doTinCay': laMang ? 'loi_mang' : 'loi_cong_cu',
        'diem': 0,
        'wikidata': null,
        'ungVien': [],
        'truong': {
          'lat': {'cu': d.lat, 'deXuat': null},
          'lng': {'cu': d.lng, 'deXuat': null},
          'provinceId': {'cu': d.provinceId, 'deXuat': null},
          'categoryId': {'cu': d.categoryId, 'deXuat': null},
          'website': {'cu': null, 'deXuat': null},
          'sourceUrl': {'cu': null, 'deXuat': null},
          'imageCredits': {'cu': null, 'deXuat': null},
          'description': {'cu': d.moTa, 'deXuat': null, 'thamKhao': null},
        },
        'canhBao': [
          {'ma': laMang ? 'LOI_MANG' : 'LOI_CONG_CU', 'noiDung': '$e'},
        ],
      });
    }
  }
  mk.dong();

  final thoiDiem = DateTime.now().toIso8601String().substring(0, 16);
  Directory(out).createSync(recursive: true);
  final json = const JsonEncoder.withIndent('  ').convert({
    'taoLuc': thoiDiem,
    'congCu': userAgent,
    'nguon': {
      'wikidata': 'https://www.wikidata.org (CC0)',
      'wikipedia': 'https://vi.wikipedia.org (CC BY-SA 4.0, chỉ tham khảo)',
      'commons': 'https://commons.wikimedia.org (giấy phép theo từng tệp)',
    },
    'ghiChuTruong': 'Tên trường theo lược đồ v2: provinceId, categoryId, '
        'sourceUrl, imageCredits [{url, author, license, sourceUrl}]. Mỗi '
        'trường có "cu" (giá trị hiện có) và "deXuat" (đề xuất, null nếu không có).',
    'diaDanh': ketQua,
  });
  File('$out/ket_qua.json').writeAsStringSync('$json\n');
  File('$out/tom_tat.md').writeAsStringSync(taoBaoCao(ketQua, thoiDiem: thoiDiem));

  final dem = <String, int>{};
  for (final k in ketQua) {
    dem.update(k['doTinCay'] as String, (v) => v + 1, ifAbsent: () => 1);
  }
  stdout.writeln('\nXong ${ketQua.length} địa danh trong '
      '${DateTime.now().difference(batDau).inSeconds}s '
      '(gọi mạng ${mk.soLanGoiMang}, trúng cache ${mk.soLanTrungCache}).');
  stdout.writeln('Độ tin cậy: $dem');
  stdout.writeln('Đã ghi $out/ket_qua.json và $out/tom_tat.md');
}
