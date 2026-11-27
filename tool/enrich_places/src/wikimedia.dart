/// Gọi Wikidata, Wikipedia tiếng Việt và Wikimedia Commons (không cần khoá).
library;

import 'may_khach.dart';

const _wikidata = 'www.wikidata.org';
const _viwiki = 'vi.wikipedia.org';
const _commons = 'commons.wikimedia.org';

/// Thực thể Wikidata rút gọn.
class ThucThe {
  ThucThe(this.id, this._raw);

  final String id;
  final Map<String, dynamic> _raw;

  String get url => 'https://www.wikidata.org/wiki/$id';

  String? nhan(String lang) =>
      ((_raw['labels'] as Map?)?[lang] as Map?)?['value'] as String?;

  String? moTa(String lang) =>
      ((_raw['descriptions'] as Map?)?[lang] as Map?)?['value'] as String?;

  List<String> biDanh(String lang) => [
        for (final a in ((_raw['aliases'] as Map?)?[lang] as List?) ?? const [])
          (a as Map)['value'] as String,
      ];

  /// Mọi tên để so khớp: nhãn + bí danh vi/en + tiêu đề bài viwiki.
  List<String> get tatCaTen => [
        ?nhan('vi'),
        ?nhan('en'),
        ...biDanh('vi'),
        ...biDanh('en'),
        ?tieuDeViwiki,
      ];

  String? get tieuDeViwiki =>
      ((_raw['sitelinks'] as Map?)?['viwiki'] as Map?)?['title'] as String?;

  List<Map<String, dynamic>> _cacKhangDinh(String p) =>
      (((_raw['claims'] as Map?)?[p] as List?) ?? const [])
          .cast<Map<String, dynamic>>();

  /// Chọn khẳng định tốt nhất: bỏ deprecated, ưu tiên preferred, rồi tới
  /// khẳng định chưa có thời điểm kết thúc (P582).
  static Map<String, dynamic>? chonKhangDinh(List<Map<String, dynamic>> ds) {
    final con = ds.where((c) => c['rank'] != 'deprecated').toList();
    if (con.isEmpty) return null;
    final uuTien = con.where((c) => c['rank'] == 'preferred').toList();
    if (uuTien.isNotEmpty) return uuTien.first;
    final conHieuLuc = con
        .where((c) => ((c['qualifiers'] as Map?)?['P582']) == null)
        .toList();
    return conHieuLuc.isNotEmpty ? conHieuLuc.first : con.first;
  }

  static Object? giaTri(Map<String, dynamic>? c) =>
      ((c?['mainsnak'] as Map?)?['datavalue'] as Map?)?['value'];

  Object? _mot(String p) => giaTri(chonKhangDinh(_cacKhangDinh(p)));

  List<String> _cacId(String p) => [
        for (final c in _cacKhangDinh(p))
          if (c['rank'] != 'deprecated')
            if (giaTri(c) case {'id': final String id}) id,
      ];

  /// Toạ độ P625 (lat, lng).
  (double, double)? get toaDo {
    if (_mot('P625') case {'latitude': final num la, 'longitude': final num lo}) {
      return (la.toDouble(), lo.toDouble());
    }
    return null;
  }

  String? get anh => _mot('P18') as String?;
  String? get website => _mot('P856') as String?;
  List<String> get loai => _cacId('P31');
  List<String> get quocGia => _cacId('P17');

  /// P131 tốt nhất (đơn vị hành chính trực tiếp).
  String? get donViHanhChinh {
    if (_mot('P131') case {'id': final String id}) return id;
    return null;
  }

  /// Mọi P131 kèm có còn hiệu lực hay không (để báo Wikidata còn ghi cũ).
  List<(String, bool)> get tatCaDonVi => [
        for (final c in _cacKhangDinh('P131'))
          if (c['rank'] != 'deprecated')
            if (giaTri(c) case {'id': final String id})
              (id, ((c['qualifiers'] as Map?)?['P582']) == null),
      ];
}

class ThongTinAnh {
  ThongTinAnh({
    required this.tenFile,
    required this.urlAnh,
    required this.trangMoTa,
    this.tacGia,
    this.giayPhep,
    this.urlGiayPhep,
    this.mime,
    this.rong,
    this.cao,
  });

  final String tenFile;
  final String urlAnh;
  final String trangMoTa;
  final String? tacGia;
  final String? giayPhep;
  final String? urlGiayPhep;
  final String? mime;
  final int? rong;
  final int? cao;
}

class TomTatWiki {
  TomTatWiki({
    required this.tieuDe,
    required this.url,
    required this.tomTat,
    this.wikibaseItem,
  });

  final String tieuDe;
  final String url;
  final String tomTat;
  final String? wikibaseItem;
}

/// Bỏ thẻ HTML, gộp khoảng trắng (dùng cho trường Artist của Commons).
String boHtml(String s) => s
    .replaceAll(RegExp(r'<[^>]*>'), ' ')
    .replaceAll('&amp;', '&')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&#160;', ' ')
    .replaceAll('&quot;', '"')
    .replaceAll('&#039;', "'")
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

class Wikimedia {
  Wikimedia(this.mk);

  final MayKhach mk;
  final Map<String, ThucThe> _boNho = {};

  Uri _api(String host, Map<String, String> q) =>
      Uri.https(host, '/w/api.php', {'format': 'json', ...q});

  /// Tìm theo nhãn/bí danh (wbsearchentities).
  Future<List<String>> timNhan(String tuKhoa, {int gioiHan = 7}) async {
    final r = await mk.get(_api(_wikidata, {
      'action': 'wbsearchentities',
      'search': tuKhoa,
      'language': 'vi',
      'uselang': 'vi',
      'type': 'item',
      'limit': '$gioiHan',
    }));
    if (!r.ok) return [];
    return [
      for (final e in (r.json['search'] as List? ?? const []))
        (e as Map)['id'] as String,
    ];
  }

  /// Tìm toàn văn trên Wikidata, lọc thực thể thuộc Việt Nam (P17=Q881).
  Future<List<String>> timToanVan(String tuKhoa, {int gioiHan = 7}) async {
    final r = await mk.get(_api(_wikidata, {
      'action': 'query',
      'list': 'search',
      'srsearch': '$tuKhoa haswbstatement:P17=Q881',
      'srlimit': '$gioiHan',
    }));
    if (!r.ok) return [];
    return [
      for (final e in ((r.json['query'] as Map?)?['search'] as List? ?? const []))
        (e as Map)['title'] as String,
    ];
  }

  /// Tìm bài trên Wikipedia tiếng Việt, trả về QID của các bài.
  Future<List<String>> timViwiki(String tuKhoa, {int gioiHan = 5}) async {
    final r = await mk.get(_api(_viwiki, {
      'action': 'query',
      'generator': 'search',
      'gsrsearch': tuKhoa,
      'gsrlimit': '$gioiHan',
      'prop': 'pageprops',
      'ppprop': 'wikibase_item',
      'formatversion': '2',
    }));
    if (!r.ok) return [];
    final pages = ((r.json['query'] as Map?)?['pages'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
      ..sort((a, b) => (a['index'] as int).compareTo(b['index'] as int));
    return [
      for (final p in pages)
        if ((p['pageprops'] as Map?)?['wikibase_item'] case final String q) q,
    ];
  }

  /// Lấy đầy đủ thực thể (nhãn, mô tả, khẳng định, liên kết viwiki).
  Future<Map<String, ThucThe>> layThucThe(List<String> ids) async {
    final can = ids.where((i) => !_boNho.containsKey(i)).toSet().toList();
    for (var i = 0; i < can.length; i += 50) {
      final lo = can.sublist(i, (i + 50).clamp(0, can.length))..sort();
      final r = await mk.get(_api(_wikidata, {
        'action': 'wbgetentities',
        'ids': lo.join('|'),
        'props': 'labels|aliases|descriptions|claims|sitelinks',
        'languages': 'vi|en',
        'sitefilter': 'viwiki',
      }));
      if (!r.ok) continue;
      final ents = (r.json['entities'] as Map?)?.cast<String, dynamic>() ?? {};
      for (final e in ents.entries) {
        final m = e.value as Map<String, dynamic>;
        if (m.containsKey('missing')) continue;
        _boNho[e.key] = ThucThe(e.key, m);
      }
    }
    return {for (final i in ids) if (_boNho[i] != null) i: _boNho[i]!};
  }

  final Map<String, Map<String, String>> _nhanBoNho = {};

  /// Chỉ lấy nhãn vi/en (nhẹ, dùng cho P31 và đơn vị hành chính).
  Future<Map<String, Map<String, String>>> layNhan(List<String> ids) async {
    final can = ids.where((i) => !_nhanBoNho.containsKey(i)).toSet().toList()
      ..sort();
    for (var i = 0; i < can.length; i += 50) {
      final lo = can.sublist(i, (i + 50).clamp(0, can.length));
      final r = await mk.get(_api(_wikidata, {
        'action': 'wbgetentities',
        'ids': lo.join('|'),
        'props': 'labels',
        'languages': 'vi|en',
      }));
      if (!r.ok) continue;
      final ents = (r.json['entities'] as Map?)?.cast<String, dynamic>() ?? {};
      for (final e in ents.entries) {
        final labels = ((e.value as Map)['labels'] as Map?) ?? {};
        _nhanBoNho[e.key] = {
          for (final l in labels.entries)
            l.key as String: (l.value as Map)['value'] as String,
        };
      }
    }
    return {for (final i in ids) i: _nhanBoNho[i] ?? const {}};
  }

  /// Các P131 của một thực thể (gọn, qua wbgetclaims): (id, còn hiệu lực).
  Future<List<(String, bool)>> layDonVi(String id) async {
    final r = await mk.get(_api(_wikidata, {
      'action': 'wbgetclaims',
      'entity': id,
      'property': 'P131',
    }));
    if (!r.ok) return [];
    final ds = (((r.json['claims'] as Map?)?['P131'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();
    final tot = ThucThe.chonKhangDinh(ds);
    final kq = <(String, bool)>[];
    // Khẳng định tốt nhất đứng đầu.
    for (final c in [?tot, ...ds.where((c) => c != tot)]) {
      if (c['rank'] == 'deprecated') continue;
      if (ThucThe.giaTri(c) case {'id': final String q}) {
        kq.add((q, ((c['qualifiers'] as Map?)?['P582']) == null));
      }
    }
    return kq;
  }

  /// Thông tin ảnh Commons: URL bản 1600px, tác giả, giấy phép.
  Future<ThongTinAnh?> layAnh(String tenFile) async {
    final r = await mk.get(_api(_commons, {
      'action': 'query',
      'titles': 'File:$tenFile',
      'prop': 'imageinfo',
      'iiprop': 'url|size|mime|extmetadata',
      'iiurlwidth': '1600',
      'iiextmetadatafilter':
          'Artist|LicenseShortName|LicenseUrl|UsageTerms|AttributionRequired',
      'formatversion': '2',
    }));
    if (!r.ok) return null;
    final pages = ((r.json['query'] as Map?)?['pages'] as List?) ?? const [];
    if (pages.isEmpty) return null;
    final page = pages.first as Map<String, dynamic>;
    final info = ((page['imageinfo'] as List?) ?? const []);
    if (info.isEmpty) return null;
    final ii = info.first as Map<String, dynamic>;
    final meta = (ii['extmetadata'] as Map?)?.cast<String, dynamic>() ?? {};
    String? mv(String k) {
      final v = (meta[k] as Map?)?['value'];
      if (v == null) return null;
      final s = boHtml('$v');
      return s.isEmpty ? null : s;
    }

    return ThongTinAnh(
      tenFile: tenFile,
      urlAnh: (ii['thumburl'] ?? ii['url']) as String,
      trangMoTa: ii['descriptionurl'] as String? ??
          'https://commons.wikimedia.org/wiki/File:${Uri.encodeComponent(tenFile.replaceAll(' ', '_'))}',
      tacGia: mv('Artist'),
      giayPhep: mv('LicenseShortName') ?? mv('UsageTerms'),
      urlGiayPhep: mv('LicenseUrl'),
      mime: ii['mime'] as String?,
      rong: ii['width'] as int?,
      cao: ii['height'] as int?,
    );
  }

  /// Ảnh có mở được không (HEAD): (mã HTTP, content-type).
  Future<(int, String?)> kiemTraAnh(String url) async {
    final r = await mk.get(Uri.parse(url), chiKiemTra: true);
    return (r.ma, r.kieu);
  }

  /// Tóm tắt bài viwiki qua REST `page/summary`.
  Future<TomTatWiki?> layTomTat(String tieuDe) async {
    final duong = Uri.encodeComponent(tieuDe.replaceAll(' ', '_'));
    final r = await mk.get(
        Uri.parse('https://$_viwiki/api/rest_v1/page/summary/$duong'));
    if (!r.ok) return null;
    final j = r.json;
    final url = (((j['content_urls'] as Map?)?['desktop'] as Map?)?['page']
            as String?) ??
        'https://$_viwiki/wiki/$duong';
    return TomTatWiki(
      tieuDe: j['title'] as String? ?? tieuDe,
      url: url,
      tomTat: j['extract'] as String? ?? '',
      wikibaseItem: j['wikibase_item'] as String?,
    );
  }
}
