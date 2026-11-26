import '../services/remote_store.dart';
import '../utils/text_utils.dart';

/// Trạng thái bài viết. Firestore lưu [name]; [label] chỉ để hiển thị.
enum PostStatus {
  published('Đã xuất bản'),
  draft('Bản nháp'),
  hidden('Đã ẩn');

  const PostStatus(this.label);
  final String label;

  /// Nhận cả mã (`published`) lẫn nhãn tiếng Việt của dữ liệu cũ. Giá trị lạ
  /// coi là đã xuất bản để bài không tự biến mất.
  static PostStatus parse(Object? value) {
    for (final s in values) {
      if (s.name == value || s.label == value) return s;
    }
    return published;
  }

  static PostStatus fromLabel(String? label) => parse(label);
}

/// Bài viết cẩm nang (do admin quản lý) hoặc bài cộng đồng ([isCommunity]).
class Post {
  Post({
    required this.id,
    required this.title,
    required this.author,
    required this.summary,
    required this.content,
    required this.categories,
    this.imageUrl,
    this.authorId,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.status = PostStatus.published,
    this.isLiked = false,
    this.likeCount = 0,
    this.isBookmarked = false,
    this.isCommunity = false,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? createdAt ?? DateTime.now();

  final String id;
  final String title;
  final String author;

  /// `null` với bài mẫu.
  final String? authorId;
  final String summary;
  final String content;
  final List<String> categories;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final PostStatus status;
  final bool isCommunity;

  bool isLiked;

  /// Bản Firestore luôn bằng số phần tử `likedBy`.
  int likeCount;
  bool isBookmarked;

  bool get isPublished => status == PostStatus.published;

  /// Ngày đăng, dạng `dd/MM/yyyy`.
  String get createdLabel => formatDate(createdAt);

  /// Ngày sửa gần nhất, dạng `dd/MM/yyyy`.
  String get updatedLabel => formatDate(updatedAt);

  Post copyWith({
    String? title,
    String? author,
    String? summary,
    String? content,
    List<String>? categories,
    String? imageUrl,
    PostStatus? status,
    DateTime? updatedAt,
  }) {
    return Post(
      id: id,
      title: title ?? this.title,
      author: author ?? this.author,
      authorId: authorId,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      summary: summary ?? this.summary,
      content: content ?? this.content,
      categories: categories ?? this.categories,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      isLiked: isLiked,
      likeCount: likeCount,
      isBookmarked: isBookmarked,
      isCommunity: isCommunity,
    );
  }

  /// Không gồm `likedBy`, `bookmarkedBy`, `likeCount`: PostProvider ghi các
  /// trường này riêng để không đè lượt thích thật.
  Map<String, dynamic> toMap() => {
    'title': title,
    'author': author,
    'authorId': authorId,
    'summary': summary,
    'content': content,
    'categories': categories,
    'imageUrl': imageUrl,
    'status': status.name,
    'isCommunity': isCommunity,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  /// Dữ liệu cũ: không có `createdAt` thì lấy từ `date` (`dd/MM/yyyy`),
  /// `likeCount` tính lại từ `likedBy` nếu có mảng này.
  static Post fromMap(Map<String, dynamic> m) {
    final createdAt =
        readDate(m['createdAt']) ??
        parseVietnameseDate(m['date'] as String?) ??
        DateTime.fromMillisecondsSinceEpoch(0);
    return Post(
      id: '${m['id']}',
      title: '${m['title'] ?? ''}',
      author: '${m['author'] ?? ''}',
      authorId: m['authorId'] as String?,
      summary: '${m['summary'] ?? ''}',
      content: '${m['content'] ?? ''}',
      categories: readStringList(m['categories']),
      imageUrl: m['imageUrl'] as String?,
      createdAt: createdAt,
      updatedAt: readDate(m['updatedAt']) ?? createdAt,
      status: PostStatus.parse(m['status']),
      isCommunity: m['isCommunity'] == true,
      likeCount: m['likedBy'] is List
          ? readStringList(m['likedBy']).toSet().length
          : (m['likeCount'] as num?)?.toInt() ?? 0,
    );
  }
}
