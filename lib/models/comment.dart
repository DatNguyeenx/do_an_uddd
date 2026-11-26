import '../services/remote_store.dart';
import '../utils/text_utils.dart';

/// Bình luận của bài viết. Firestore lưu phẳng, trả lời trỏ về bình luận cha
/// bằng [parentId]; [replies] chỉ dựng trong bộ nhớ.
class Comment {
  Comment({
    required this.id,
    required this.postId,
    required this.author,
    required this.content,
    this.authorId,
    this.createdAt,
    DateTime? updatedAt,
    this.isLiked = false,
    this.likeCount = 0,
    this.parentId,
    List<Comment>? replies,
  }) : updatedAt = updatedAt ?? createdAt,
       replies = replies ?? [];

  final String id;
  final String postId;
  final String author;

  /// `null` với dữ liệu mẫu.
  final String? authorId;
  final String content;

  /// `null` với bình luận cũ không còn suy ra được ngày.
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool isLiked;

  /// Bản Firestore luôn bằng số phần tử `likedBy`.
  int likeCount;

  final String? parentId;
  List<Comment> replies;

  /// "Vừa xong", "2 giờ trước"...; rỗng nếu không có ngày.
  String timeLabel({DateTime? now}) {
    final at = createdAt;
    return at == null ? '' : relativeTime(at, now: now);
  }

  Comment copyWith({
    String? id,
    String? postId,
    String? author,
    String? content,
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
      updatedAt: updatedAt,
      content: content ?? this.content,
      isLiked: isLiked ?? this.isLiked,
      likeCount: likeCount ?? this.likeCount,
      parentId: parentId ?? this.parentId,
      replies: replies ?? this.replies,
    );
  }

  /// Không gồm `likedBy`, `likeCount` (CommentProvider ghi riêng).
  Map<String, dynamic> toMap() => {
    'postId': postId,
    'parentId': parentId,
    'author': author,
    'authorId': authorId,
    'content': content,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  static Comment fromMap(Map<String, dynamic> m) => Comment(
    id: '${m['id']}',
    postId: '${m['postId'] ?? ''}',
    parentId: m['parentId'] as String?,
    author: '${m['author'] ?? ''}',
    authorId: m['authorId'] as String?,
    content: '${m['content'] ?? ''}',
    createdAt:
        readDate(m['createdAt']) ?? parseVietnameseDate(m['date'] as String?),
    updatedAt: readDate(m['updatedAt']),
    likeCount: m['likedBy'] is List
        ? readStringList(m['likedBy']).toSet().length
        : (m['likeCount'] as num?)?.toInt() ?? 0,
  );
}
