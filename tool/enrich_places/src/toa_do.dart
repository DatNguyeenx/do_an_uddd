/// Kiểm tra toạ độ: khoảng cách, nằm trong lãnh thổ Việt Nam.
library;

import 'dart:math' as math;

/// Khoảng cách đường tròn lớn (km).
double khoangCachKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.sqrt(a.toDouble()));
}

/// Đường bao thô phần đất liền Việt Nam (lat, lng), đi theo chiều kim đồng
/// hồ từ Lũng Cú. Biên giới đất liền bám sát (sai số vài chục km); phía biển
/// vẽ lùi ra ngoài khơi để ôm các đảo ven bờ (Cô Tô, Bạch Long Vĩ, Cồn Cỏ,
/// Cù Lao Chàm, Lý Sơn, Phú Quý, Nam Du...). Chỉ dùng để bắt lỗi thô kiểu
/// toạ độ rơi sang Lào, Campuchia, Trung Quốc hoặc giữa biển.
const List<List<double>> duongBaoDatLien = [
  [23.40, 105.33], // Lũng Cú
  [23.12, 105.85],
  [22.95, 106.25],
  [22.92, 106.75], // Bản Giốc
  [22.45, 106.75],
  [21.99, 106.74], // Đồng Đăng
  [21.65, 107.35],
  [21.55, 107.95], // Móng Cái
  [21.35, 108.25], // ngoài khơi
  [20.95, 108.05],
  [19.95, 107.95], // ôm Bạch Long Vĩ
  [19.80, 106.40],
  [19.00, 106.05],
  [18.30, 106.45],
  [17.50, 107.05],
  [17.00, 107.50],
  [16.55, 107.95],
  [16.20, 108.50],
  [15.90, 108.80],
  [15.40, 109.40], // ôm Lý Sơn
  [14.50, 109.30],
  [13.80, 109.55],
  [13.00, 109.65],
  [12.50, 109.70], // Mũi Điện
  [11.80, 109.55],
  [11.20, 109.25],
  [10.40, 109.20], // ôm Phú Quý
  [10.10, 108.30],
  [9.50, 107.30],
  [9.40, 106.75],
  [8.90, 106.05],
  [8.35, 104.95], // Mũi Cà Mau
  [8.45, 104.45],
  [9.20, 104.55],
  [9.60, 104.25], // Nam Du
  [10.20, 104.40],
  [10.42, 104.45], // Hà Tiên (biên giới Campuchia)
  [10.62, 104.95],
  [10.75, 105.07], // Châu Đốc
  [10.97, 105.20],
  [10.93, 105.75],
  [10.88, 105.95],
  [11.05, 106.05],
  [11.10, 106.18], // Mộc Bài
  [11.55, 105.92],
  [11.78, 106.15],
  [11.95, 106.55], // Lộc Ninh
  [12.00, 106.85],
  [12.25, 107.10],
  [12.55, 107.50],
  [12.95, 107.45],
  [13.80, 107.42],
  [14.70, 107.52], // ngã ba Đông Dương
  [15.10, 107.52], // biên giới Lào
  [15.70, 107.20],
  [16.20, 107.02],
  [16.62, 106.55], // Lao Bảo
  [16.95, 106.50],
  [17.20, 106.15],
  [17.55, 105.85],
  [17.75, 105.70],
  [18.15, 105.35],
  [18.38, 105.10], // Cầu Treo
  [18.80, 104.50],
  [19.40, 104.05], // Nậm Cắn
  [19.25, 103.88],
  [19.55, 104.00],
  [19.85, 104.55],
  [20.40, 104.20],
  [20.70, 103.55],
  [21.10, 103.15],
  [21.25, 102.92], // Tây Trang
  [21.70, 102.62],
  [22.15, 102.22],
  [22.40, 102.12], // A Pa Chải
  [22.65, 102.45],
  [22.75, 102.85],
  [22.55, 103.20],
  [22.80, 103.55],
  [22.50, 103.97], // Lào Cai
  [22.80, 104.20],
  [22.82, 104.45],
  [22.90, 104.85],
  [23.30, 105.20],
];

/// Các vùng đảo xa bờ (latMin, latMax, lngMin, lngMax).
const Map<String, List<double>> vungDaoXa = {
  'Phú Quốc – Thổ Chu': [9.10, 10.50, 103.40, 104.20],
  'Côn Đảo': [8.50, 8.85, 106.45, 106.75],
  'Hoàng Sa': [15.60, 17.20, 111.00, 113.00],
  'Trường Sa': [6.50, 12.00, 111.50, 117.90],
};

bool _trongDaGiac(double lat, double lng, List<List<double>> dg) {
  var trong = false;
  for (var i = 0, j = dg.length - 1; i < dg.length; j = i++) {
    final yi = dg[i][0], xi = dg[i][1];
    final yj = dg[j][0], xj = dg[j][1];
    final cat = ((yi > lat) != (yj > lat)) &&
        (lng < (xj - xi) * (lat - yi) / (yj - yi) + xi);
    if (cat) trong = !trong;
  }
  return trong;
}

/// Toạ độ có nằm trong lãnh thổ Việt Nam (đất liền + đảo ven bờ + đảo xa).
bool trongVietNam(double lat, double lng) {
  if (_trongDaGiac(lat, lng, duongBaoDatLien)) return true;
  for (final v in vungDaoXa.values) {
    if (lat >= v[0] && lat <= v[1] && lng >= v[2] && lng <= v[3]) return true;
  }
  return false;
}

/// Tên vùng đảo xa nếu toạ độ rơi vào đó (bỏ qua kiểm tra tâm tỉnh).
String? vungDaoXaCua(double lat, double lng) {
  for (final e in vungDaoXa.entries) {
    final v = e.value;
    if (lat >= v[0] && lat <= v[1] && lng >= v[2] && lng <= v[3]) return e.key;
  }
  return null;
}

/// Mức lệch toạ độ đề xuất so với toạ độ hiện có.
enum MucLech { khop, gan, lech, xa }

/// Ngưỡng (km): ≤2 khớp, ≤10 gần (toạ độ cũ là gần đúng), ≤30 lệch, còn lại xa.
MucLech mucLech(double km) {
  if (km <= 2) return MucLech.khop;
  if (km <= 10) return MucLech.gan;
  if (km <= 30) return MucLech.lech;
  return MucLech.xa;
}

/// Điểm địa lý 0..1 cho một ứng viên theo khoảng cách tới toạ độ hiện có.
double diemKhoangCach(double? km) {
  if (km == null) return 0.3;
  if (km <= 2) return 1;
  if (km <= 10) return 0.85;
  if (km <= 30) return 0.5;
  if (km <= 100) return 0.15;
  return 0;
}
