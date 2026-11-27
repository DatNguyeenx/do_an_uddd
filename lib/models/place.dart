import '../services/remote_store.dart';

/// Thông tin bản quyền của một ảnh địa danh.
class ImageCredit {
  const ImageCredit({
    required this.url,
    this.author = '',
    this.license = '',
    this.sourceUrl = '',
  });

  final String url;
  final String author;

  /// Tên ngắn của giấy phép, ví dụ `CC BY-SA 4.0`.
  final String license;

  /// Trang mô tả ảnh (ví dụ trang `File:` trên Wikimedia Commons).
  final String sourceUrl;

  Map<String, dynamic> toMap() => {
    'url': url,
    'author': author,
    'license': license,
    'sourceUrl': sourceUrl,
  };

  static ImageCredit? fromMap(Object? value) {
    if (value is! Map) return null;
    final url = '${value['url'] ?? ''}';
    if (url.isEmpty) return null;
    return ImageCredit(
      url: url,
      author: '${value['author'] ?? ''}',
      license: '${value['license'] ?? ''}',
      sourceUrl: '${value['sourceUrl'] ?? ''}',
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ImageCredit &&
      other.url == url &&
      other.author == author &&
      other.license == license &&
      other.sourceUrl == sourceUrl;

  @override
  int get hashCode => Object.hash(url, author, license, sourceUrl);
}

/// Địa danh du lịch.
///
/// [provinceId], [categoryId] là liên kết chính. [location], [category] là
/// bản sao tên để hiển thị và để dữ liệu cũ (chỉ có tên) vẫn dùng được;
/// đổi tên tỉnh/loại hình thì [PlaceProvider] cập nhật lan sang.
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
    this.provinceId,
    this.categoryId,
    this.lat,
    this.lng,
    this.isHidden = false,
    this.sourceUrl,
    this.imageCredits = const [],
    this.createdAt,
    this.updatedAt,
  }) : address = address ?? location;

  final String id;
  final String name;

  /// `null` với dữ liệu cũ chưa gắn id; PlaceProvider suy ra theo tên.
  final String? provinceId;
  final String? categoryId;

  /// Tên tỉnh/thành.
  final String location;

  /// Tên loại hình (Biển đảo, Núi rừng, Văn hóa...).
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

  /// Trang nguồn của nội dung (Wikipedia, Wikidata...).
  final String? sourceUrl;
  final List<ImageCredit> imageCredits;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get hasCoordinates => lat != null && lng != null;

  /// Ghi nguồn của ảnh đại diện [imageUrl], nếu có.
  ImageCredit? get imageCredit =>
      imageCredits.where((c) => c.url == imageUrl).firstOrNull;

  Place copyWith({
    String? name,
    String? provinceId,
    String? categoryId,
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
    String? sourceUrl,
    List<ImageCredit>? imageCredits,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Place(
      id: id,
      name: name ?? this.name,
      provinceId: provinceId ?? this.provinceId,
      categoryId: categoryId ?? this.categoryId,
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
      sourceUrl: sourceUrl ?? this.sourceUrl,
      imageCredits: imageCredits ?? this.imageCredits,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Gắn lại id tỉnh/loại hình, kể cả đặt về `null` (copyWith không làm
  /// được việc này).
  Place withTaxonomyIds(String? provinceId, String? categoryId) => Place(
    id: id,
    name: name,
    provinceId: provinceId,
    categoryId: categoryId,
    location: location,
    category: category,
    rating: rating,
    reviewCount: reviewCount,
    description: description,
    imageUrl: imageUrl,
    address: address,
    lat: lat,
    lng: lng,
    isHidden: isHidden,
    sourceUrl: sourceUrl,
    imageCredits: imageCredits,
    createdAt: createdAt,
    updatedAt: updatedAt,
  );

  /// Không gồm `createdAt`, `updatedAt` (PlaceProvider ghi theo từng thao tác).
  Map<String, dynamic> toMap() => {
    'name': name,
    'provinceId': provinceId,
    'categoryId': categoryId,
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
    'sourceUrl': sourceUrl,
    'imageCredits': [for (final c in imageCredits) c.toMap()],
  };

  static Place fromMap(Map<String, dynamic> m) {
    String? optional(String key) {
      final v = m[key];
      return v is String && v.isNotEmpty ? v : null;
    }

    return Place(
      id: '${m['id']}',
      name: '${m['name'] ?? ''}',
      provinceId: optional('provinceId'),
      categoryId: optional('categoryId'),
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
      sourceUrl: optional('sourceUrl'),
      imageCredits: m['imageCredits'] is List
          ? List.unmodifiable(
              (m['imageCredits'] as List).map(ImageCredit.fromMap).nonNulls,
            )
          : const [],
      createdAt: readDate(m['createdAt']),
      updatedAt: readDate(m['updatedAt']),
    );
  }
}
