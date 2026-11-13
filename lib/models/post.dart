/// Trạng thái hiển thị của bài viết cẩm nang.
enum PostStatus {
  published('Đã xuất bản'),
  draft('Bản nháp'),
  hidden('Đã ẩn');

  const PostStatus(this.label);
  final String label;

  static PostStatus fromLabel(String? label) => PostStatus.values.firstWhere(
        (s) => s.label == label,
        orElse: () => PostStatus.published,
      );
}

/// Bài viết cẩm nang (do admin quản lý) hoặc bài cộng đồng ([isCommunity]).
class Post {
  Post({
    required this.id,
    required this.title,
    required this.author,
    required this.date,
    required this.summary,
    required this.content,
    required this.categories,
    this.imageUrl,
    this.authorId,
    this.createdAt,
    this.status = PostStatus.published,
    this.isLiked = false,
    this.likeCount = 124,
    this.isBookMarked = false,
    this.isCommunity = false,
  });

  final String id;
  final String title;
  final String author;

  /// `null` với dữ liệu mẫu; bằng `ProfileProvider.userId` với bài do người
  /// dùng hiện tại đăng.
  final String? authorId;
  final String date;
  final String summary;
  final String content;
  final List<String> categories;
  final String? imageUrl;

  /// Dùng để sắp xếp (mới nhất trước) khi đọc từ Firestore.
  final DateTime? createdAt;
  final PostStatus status;
  final bool isCommunity;

  bool isLiked;
  int likeCount;
  bool isBookMarked;

  bool get isPublished => status == PostStatus.published;

  Post copyWith({
    String? title,
    String? author,
    String? date,
    String? summary,
    String? content,
    List<String>? categories,
    String? imageUrl,
    PostStatus? status,
  }) {
    return Post(
      id: id,
      title: title ?? this.title,
      author: author ?? this.author,
      authorId: authorId,
      createdAt: createdAt,
      date: date ?? this.date,
      summary: summary ?? this.summary,
      content: content ?? this.content,
      categories: categories ?? this.categories,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      isLiked: isLiked,
      likeCount: likeCount,
      isBookMarked: isBookMarked,
      isCommunity: isCommunity,
    );
  }

  /// Không gồm lượt thích/lưu theo người dùng (lưu ở `likedBy`,
  /// `bookmarkedBy`, do PostProvider quản lý).
  Map<String, dynamic> toMap() => {
        'title': title,
        'author': author,
        'authorId': authorId,
        'date': date,
        'summary': summary,
        'content': content,
        'categories': categories,
        'imageUrl': imageUrl,
        'status': status.name,
        'isCommunity': isCommunity,
        'likeCount': likeCount,
        'createdAt': createdAt,
      };

  static Post fromMap(Map<String, dynamic> m) => Post(
        id: '${m['id']}',
        title: '${m['title'] ?? ''}',
        author: '${m['author'] ?? ''}',
        authorId: m['authorId'] as String?,
        date: '${m['date'] ?? ''}',
        summary: '${m['summary'] ?? ''}',
        content: '${m['content'] ?? ''}',
        categories: m['categories'] is List
            ? (m['categories'] as List).map((e) => '$e').toList()
            : const [],
        imageUrl: m['imageUrl'] as String?,
        createdAt: m['createdAt'] is DateTime ? m['createdAt'] as DateTime : null,
        status: PostStatus.values.firstWhere(
          (s) => s.name == m['status'],
          orElse: () => PostStatus.published,
        ),
        isCommunity: m['isCommunity'] == true,
        likeCount: (m['likeCount'] as num?)?.toInt() ?? 0,
      );
}
