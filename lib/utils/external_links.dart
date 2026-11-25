import '../models/place.dart';

/// Link tìm dịch vụ quanh địa danh trên Google Maps và Booking.com.
/// Không cần khoá API; dùng lại được khi có dữ liệu dịch vụ riêng.
abstract final class ExternalLinks {
  static Uri googleMapsSearch(String keyword, Place place) {
    final near = place.hasCoordinates
        ? '${place.lat},${place.lng}'
        : placeQuery(place);
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '$keyword gần $near',
    });
  }

  static Uri hotelsNear(Place place) => googleMapsSearch('khách sạn', place);

  static Uri restaurantsNear(Place place) => googleMapsSearch('quán ăn', place);

  static Uri bookingSearch(Place place) => Uri.https(
    'www.booking.com',
    '/searchresults.html',
    {'ss': placeQuery(place)},
  );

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
