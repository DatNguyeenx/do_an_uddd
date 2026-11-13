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
  });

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

  Review copyWith({
    String? author,
    int? stars,
    String? content,
    bool? isHidden,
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
      );

  Map<String, dynamic> toMap() => {
        'placeId': placeId,
        'author': author,
        'authorId': authorId,
        'stars': stars,
        'content': content,
        'createdAt': createdAt,
        'isHidden': isHidden,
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
      );
}
