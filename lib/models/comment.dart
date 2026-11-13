class Comment {
  final String id;
  final String postId;
  final String author;

  /// `null` với dữ liệu mẫu; uid người viết với bình luận mới.
  final String? authorId;
  final String content;
  final String date;
  final DateTime? createdAt;

  bool isLiked;
  int likeCount;

  final String?
      parentId; // Nếu null -> Comment cấp 1. Nếu có ID -> Là Reply cho comment đó
  List<Comment> replies; // Danh sách các câu trả lời trực tiếp cho comment này

  Comment({
    required this.id,
    required this.postId,
    required this.author,
    required this.content,
    required this.date,
    this.authorId,
    this.createdAt,
    this.isLiked = false,
    this.likeCount = 0,
    this.parentId,
    List<Comment>? replies,
  }) : replies = replies ?? [];

  Comment copyWith({
    String? id,
    String? postId,
    String? author,
    String? content,
    String? date,
    bool? isLiked,
    int? likeCount,
    String? parentId,
    List<Comment>? replies,
  }) {
    return Comment(
      id: id ?? this.id,
      postId: postId ?? this.postId,
      author: author ?? this.author,
      authorId: authorId,
      createdAt: createdAt,
      content: content ?? this.content,
      date: date ?? this.date,
      isLiked: isLiked ?? this.isLiked,
      likeCount: likeCount ?? this.likeCount,
      parentId: parentId ?? this.parentId,
      replies: replies ?? this.replies,
    );
  }

  /// Bình luận lưu phẳng trên Firestore; trả lời liên kết bằng [parentId].
  Map<String, dynamic> toMap() => {
        'postId': postId,
        'parentId': parentId,
        'author': author,
        'authorId': authorId,
        'content': content,
        'date': date,
        'likeCount': likeCount,
        'createdAt': createdAt,
      };

  static Comment fromMap(Map<String, dynamic> m) => Comment(
        id: '${m['id']}',
        postId: '${m['postId'] ?? ''}',
        parentId: m['parentId'] as String?,
        author: '${m['author'] ?? ''}',
        authorId: m['authorId'] as String?,
        content: '${m['content'] ?? ''}',
        date: '${m['date'] ?? ''}',
        createdAt: m['createdAt'] is DateTime ? m['createdAt'] as DateTime : null,
        likeCount: (m['likeCount'] as num?)?.toInt() ?? 0,
      );
}
