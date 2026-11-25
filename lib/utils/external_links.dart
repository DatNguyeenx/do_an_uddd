import '../models/place.dart';

/// Link tìm dịch vụ quanh địa danh trên Google Maps và Booking.com.
/// Không cần khoá API; dùng lại được khi có dữ liệu dịch vụ riêng.
abstract final class ExternalLinks {
  /// Tìm theo tên địa danh: app Google Maps bỏ qua toạ độ trong link tìm
  /// kiếm và tìm quanh vị trí hiện tại của máy.
  static Uri googleMapsSearch(String keyword, Place place) =>
      Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': '$keyword gần ${placeQuery(place)}',
      });

  static Uri hotelsNear(Place place) => googleMapsSearch('khách sạn', place);

  /// "nhà hàng" cho kết quả ổn định hơn "quán ăn" với địa danh là vùng nước.
  static Uri restaurantsNear(Place place) =>
      googleMapsSearch('nhà hàng', place);

  /// Booking chỉ nhận ra tên tỉnh/thành; tên địa danh dài bị đổi thành
  /// "quanh vị trí hiện tại".
  static Uri bookingSearch(Place place) {
    final location = place.location.trim();
    return Uri.https('www.booking.com', '/searchresults.html', {
      'ss': location.isEmpty ? place.name.trim() : location,
    });
  }

  /// "Tên địa danh, Tỉnh/thành", bỏ tỉnh nếu tên đã chứa nó.
  static String placeQuery(Place place) {
    final name = place.name.trim();
    final location = place.location.trim();
    if (location.isEmpty ||
        name.toLowerCase().contains(location.toLowerCase())) {
      return name;
    }
    return '$name, $location';
  }
}
