/// HTTP có giới hạn tốc độ (~1 yêu cầu/giây) và cache trên đĩa.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Lỗi tạm thời (429, 5xx, mất mạng) còn nguyên sau khi đã thử lại hết lượt.
class LoiMangTamThoi implements Exception {
  LoiMangTamThoi(this.uri, this.ma);
  final Uri uri;
  final int ma;
  @override
  String toString() => 'Lỗi mạng tạm thời $ma từ ${uri.host}';
}

/// User-Agent chung chung, không chứa thông tin cá nhân.
const userAgent = 'VietDiDataTool/0.1 (offline data review script; dart-http)';

/// Băm FNV-1a 64 bit, đủ để đặt tên file cache. Kết quả có thể bắt đầu bằng
/// '-' (int của Dart có dấu); giữ nguyên để không làm mất cache đã có.
String bam(String s) {
  var h = 0xcbf29ce484222325;
  for (final b in utf8.encode(s)) {
    h ^= b;
    h = h * 0x100000001b3; // int 64 bit tự tràn vòng
  }
  return h.toRadixString(16).padLeft(16, '0');
}

class PhanHoi {
  PhanHoi(this.ma, this.noiDung, this.kieu);

  final int ma;
  final String noiDung;
  final String? kieu;

  bool get ok => ma >= 200 && ma < 300;

  Map<String, dynamic> get json => jsonDecode(noiDung) as Map<String, dynamic>;

  Map<String, dynamic> toMap() => {'ma': ma, 'kieu': kieu, 'noiDung': noiDung};

  static PhanHoi fromMap(Map<String, dynamic> m) =>
      PhanHoi(m['ma'] as int, m['noiDung'] as String, m['kieu'] as String?);
}

class MayKhach {
  MayKhach({
    required this.thuMucCache,
    this.khoangCach = const Duration(milliseconds: 1100),
    this.chiDungCache = false,
    http.Client? client,
  }) : _client = client ?? http.Client(),
       _khoang = khoangCach {
    Directory(thuMucCache).createSync(recursive: true);
  }

  final String thuMucCache;
  final Duration khoangCach;

  /// Khoảng cách thực tế giữa hai lần gọi; tự giãn thêm sau mỗi lần bị 429.
  Duration _khoang;

  /// Không gọi mạng; thiếu cache thì báo lỗi (dùng khi chạy lại offline).
  final bool chiDungCache;
  final http.Client _client;
  DateTime _lanCuoi = DateTime.fromMillisecondsSinceEpoch(0);

  int soLanGoiMang = 0;
  int soLanTrungCache = 0;

  Future<void> _cho() async {
    final con = _lanCuoi.add(_khoang).difference(DateTime.now());
    if (!con.isNegative) await Future<void>.delayed(con);
    _lanCuoi = DateTime.now();
  }

  File _fileCache(String khoa) => File('$thuMucCache/${bam(khoa)}.json');

  /// GET có cache. [chiKiemTra]: dùng HEAD (kiểm tra ảnh mở được), không
  /// lưu nội dung.
  Future<PhanHoi> get(Uri uri, {bool chiKiemTra = false}) async {
    final khoa = '${chiKiemTra ? 'HEAD' : 'GET'} $uri';
    final f = _fileCache(khoa);
    if (f.existsSync()) {
      soLanTrungCache++;
      return PhanHoi.fromMap(
          jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
    }
    if (chiDungCache) {
      throw StateError('Chưa có cache cho $uri (đang chạy --chi-cache)');
    }
    PhanHoi? kq;
    for (var lan = 0; lan < 4; lan++) {
      await _cho();
      soLanGoiMang++;
      try {
        final headers = {
          'User-Agent': userAgent,
          'Api-User-Agent': userAgent,
          'Accept': chiKiemTra ? '*/*' : 'application/json',
        };
        final r = chiKiemTra
            ? await _client.head(uri, headers: headers).timeout(
                const Duration(seconds: 30))
            : await _client.get(uri, headers: headers).timeout(
                const Duration(seconds: 60));
        kq = PhanHoi(
            r.statusCode, chiKiemTra ? '' : utf8.decode(r.bodyBytes),
            r.headers['content-type']);
        // Bị giới hạn hoặc máy chủ bận: chờ rồi thử lại.
        final ban = r.statusCode == 429 || r.statusCode >= 500 ||
            (!chiKiemTra && kq.noiDung.contains('"code":"maxlag"'));
        if (!ban) break;
        final sau = int.tryParse(r.headers['retry-after'] ?? '') ?? 5 * (lan + 1);
        if (r.statusCode == 429 && _khoang < const Duration(seconds: 3)) {
          _khoang += const Duration(milliseconds: 400);
        }
        stderr.writeln('  … ${r.statusCode} từ ${uri.host}, chờ ${sau}s '
            '(nhịp mới ${_khoang.inMilliseconds} ms)');
        await Future<void>.delayed(Duration(seconds: sau));
      } on TimeoutException {
        kq = PhanHoi(599, '', null);
      } on SocketException catch (e) {
        kq = PhanHoi(598, '', null);
        stderr.writeln('  … lỗi mạng: ${e.message}, thử lại');
        await Future<void>.delayed(Duration(seconds: 3 * (lan + 1)));
      }
    }
    // Hết lượt thử mà vẫn bị giới hạn/lỗi máy chủ: báo lỗi thay vì trả về
    // phản hồi rỗng, để không bị hiểu nhầm thành "không tìm thấy".
    if (kq!.ma >= 500 || kq.ma == 429) {
      throw LoiMangTamThoi(uri, kq.ma);
    }
    // Chỉ cache phản hồi xác định (2xx/4xx).
    f.writeAsStringSync(jsonEncode(kq.toMap()));
    return kq;
  }

  void dong() => _client.close();
}
