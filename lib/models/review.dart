/// Đánh giá của người dùng cho một địa danh.
class Review {
  const Review({
    required this.id,
    required this.placeId,
    required this.author,
    required this.stars,
    required this.content,
    required this.createdAt,
    this.authorId,
    this.isHidden = false,
    this.photos = const [],
  });

  static const maxPhotos = 3;

  final String id;
  final String placeId;
  final String author;

  /// `null` với dữ liệu mẫu; bằng `ProfileProvider.userId` với đánh giá do
  /// người dùng hiện tại gửi.
  final String? authorId;

  /// 1–5 sao.
  final int stars;
  final String content;
  final DateTime createdAt;

  /// Admin ẩn đánh giá không phù hợp.
  final bool isHidden;

  /// Link ảnh (Cloudinary) du khách đính kèm, tối đa [maxPhotos].
  final List<String> photos;

  Review copyWith({
    String? author,
    int? stars,
    String? content,
    bool? isHidden,
    List<String>? photos,
  }) =>
      Review(
        id: id,
        placeId: placeId,
        author: author ?? this.author,
        authorId: authorId,
        stars: stars ?? this.stars,
        content: content ?? this.content,
        createdAt: createdAt,
        isHidden: isHidden ?? this.isHidden,
        photos: photos ?? this.photos,
      );

  Map<String, dynamic> toMap() => {
        'placeId': placeId,
        'author': author,
        'authorId': authorId,
        'stars': stars,
        'content': content,
        'createdAt': createdAt,
        'isHidden': isHidden,
        'photos': photos,
      };

  static Review fromMap(Map<String, dynamic> m) => Review(
        id: '${m['id']}',
        placeId: '${m['placeId'] ?? ''}',
        author: '${m['author'] ?? ''}',
        authorId: m['authorId'] as String?,
        stars: ((m['stars'] as num?)?.toInt() ?? 1).clamp(1, 5),
        content: '${m['content'] ?? ''}',
        createdAt: m['createdAt'] is DateTime
            ? m['createdAt'] as DateTime
            : DateTime.fromMillisecondsSinceEpoch(0),
        isHidden: m['isHidden'] == true,
        photos: m['photos'] is List
            ? List.unmodifiable(
                (m['photos'] as List).whereType<String>().where((u) => u.isNotEmpty),
              )
            : const [],
      );
}
