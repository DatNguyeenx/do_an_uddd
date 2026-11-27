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

  Map<String, dynamic> toMap() => {'name': name, 'description': description};

  static Province fromMap(Map<String, dynamic> m) => Province(
        id: '${m['id']}',
        name: '${m['name'] ?? ''}',
        description: '${m['description'] ?? ''}',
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

  Map<String, dynamic> toMap() => {'name': name, 'description': description};

  static PlaceCategory fromMap(Map<String, dynamic> m) => PlaceCategory(
        id: '${m['id']}',
        name: '${m['name'] ?? ''}',
        description: '${m['description'] ?? ''}',
      );
}

/// So tên tỉnh/loại hình không phân biệt hoa thường và khoảng trắng thừa.
String normalizeTaxonomyName(String name) =>
    name.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

/// Id của tỉnh/thành có tên [name], `null` nếu không có.
String? provinceIdByName(Iterable<Province> provinces, String name) {
  final key = normalizeTaxonomyName(name);
  if (key.isEmpty) return null;
  return provinces
      .where((p) => normalizeTaxonomyName(p.name) == key)
      .firstOrNull
      ?.id;
}

/// Id của loại hình có tên [name], `null` nếu không có.
String? categoryIdByName(Iterable<PlaceCategory> categories, String name) {
  final key = normalizeTaxonomyName(name);
  if (key.isEmpty) return null;
  return categories
      .where((c) => normalizeTaxonomyName(c.name) == key)
      .firstOrNull
      ?.id;
}
