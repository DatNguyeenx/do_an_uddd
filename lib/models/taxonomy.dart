/// Tỉnh/thành do admin quản lý.
class Province {
  const Province({required this.id, required this.name, this.description = ''});

  final String id;
  final String name;
  final String description;

  Province copyWith({String? name, String? description}) => Province(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
      );
}

/// Loại hình du lịch (Biển, Núi, Văn hóa...). Không đặt tên `Category` để
/// tránh trùng với annotation `Category` của `package:flutter/foundation.dart`.
class PlaceCategory {
  const PlaceCategory({
    required this.id,
    required this.name,
    this.description = '',
  });

  final String id;
  final String name;
  final String description;

  PlaceCategory copyWith({String? name, String? description}) => PlaceCategory(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
      );
}
