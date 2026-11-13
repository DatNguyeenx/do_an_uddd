/// Địa danh du lịch.
///
/// [location] và [category] lưu theo *tên* tỉnh/thành và loại hình; đổi tên
/// trong trang quản trị sẽ được [PlaceProvider] cập nhật lan sang địa danh.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.location,
    required this.category,
    required this.rating,
    required this.reviewCount,
    required this.description,
    required this.imageUrl,
    String? address,
    this.lat,
    this.lng,
    this.isHidden = false,
  }) : address = address ?? location;

  final String id;
  final String name;

  /// Tên tỉnh/thành.
  final String location;

  /// Tên loại hình (Biển, Núi, Văn hóa...).
  final String category;

  /// Điểm và số lượt đánh giá có sẵn từ dữ liệu mẫu (không gồm đánh giá
  /// người dùng gửi trong app). Điểm hiển thị do [PlaceProvider.ratingOf] tính.
  final double rating;
  final int reviewCount;

  final String description;
  final String imageUrl;
  final String address;

  /// Toạ độ (độ thập phân). `null` nếu chưa nhập.
  final double? lat;
  final double? lng;

  /// Ẩn với người dùng, chỉ admin thấy.
  final bool isHidden;

  bool get hasCoordinates => lat != null && lng != null;

  Place copyWith({
    String? name,
    String? location,
    String? category,
    double? rating,
    int? reviewCount,
    String? description,
    String? imageUrl,
    String? address,
    double? lat,
    double? lng,
    bool clearCoordinates = false,
    bool? isHidden,
  }) {
    return Place(
      id: id,
      name: name ?? this.name,
      location: location ?? this.location,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      address: address ?? this.address,
      lat: clearCoordinates ? null : (lat ?? this.lat),
      lng: clearCoordinates ? null : (lng ?? this.lng),
      isHidden: isHidden ?? this.isHidden,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'location': location,
        'category': category,
        'rating': rating,
        'reviewCount': reviewCount,
        'description': description,
        'imageUrl': imageUrl,
        'address': address,
        'lat': lat,
        'lng': lng,
        'isHidden': isHidden,
      };

  static Place fromMap(Map<String, dynamic> m) => Place(
        id: '${m['id']}',
        name: '${m['name'] ?? ''}',
        location: '${m['location'] ?? ''}',
        category: '${m['category'] ?? ''}',
        rating: (m['rating'] as num?)?.toDouble() ?? 0,
        reviewCount: (m['reviewCount'] as num?)?.toInt() ?? 0,
        description: '${m['description'] ?? ''}',
        imageUrl: '${m['imageUrl'] ?? ''}',
        address: m['address'] as String?,
        lat: (m['lat'] as num?)?.toDouble(),
        lng: (m['lng'] as num?)?.toDouble(),
        isHidden: m['isHidden'] == true,
      );
}
