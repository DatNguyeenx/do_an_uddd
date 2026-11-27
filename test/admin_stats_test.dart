import 'package:do_an/models/comment.dart';
import 'package:do_an/models/place.dart';
import 'package:do_an/models/post.dart';
import 'package:do_an/services/admin_stats.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime(2026, 11, 27, 9);

Post _post(
  String id, {
  bool community = false,
  int likes = 0,
  String author = 'Lan',
  String? authorId,
  DateTime? at,
  PostStatus status = PostStatus.published,
}) => Post(
  id: id,
  title: 'Bài $id',
  author: author,
  authorId: authorId,
  summary: '',
  content: '',
  categories: const [],
  likeCount: likes,
  isCommunity: community,
  createdAt: at ?? DateTime(2026, 11, 20),
  status: status,
);

Place _place(
  String id, {
  String category = 'Biển',
  double rating = 4,
  int reviews = 10,
  bool hidden = false,
}) => Place(
  id: id,
  name: 'Nơi $id',
  location: 'Đà Nẵng',
  category: category,
  rating: rating,
  reviewCount: reviews,
  description: '',
  imageUrl: '',
  isHidden: hidden,
);

void main() {
  final posts = [
    _post('g1', likes: 5, author: 'Admin', at: DateTime(2026, 11, 27, 8)),
    _post('g2', likes: 1, author: 'Admin', status: PostStatus.draft),
    _post('c1', community: true, likes: 9, author: 'Minh', authorId: 'u1'),
    _post(
      'c2',
      community: true,
      author: 'Minh đổi tên',
      authorId: 'u1',
      at: DateTime(2026, 11, 26, 23, 59),
    ),
  ];
  final comments = [
    Comment(
      id: 'k1',
      postId: 'g1',
      author: 'A',
      content: '',
      createdAt: DateTime(2026, 11, 27),
      replies: [
        Comment(
          id: 'k1r',
          postId: 'g1',
          parentId: 'k1',
          author: 'B',
          content: '',
          createdAt: DateTime(2026, 11, 26),
        ),
      ],
    ),
    Comment(id: 'k2', postId: 'c1', author: 'C', content: ''),
    Comment(
      id: 'k3',
      postId: 'c2',
      author: 'D',
      content: '',
      createdAt: DateTime(2026, 10, 1),
    ),
  ];

  AdminStats stats([StatsScope scope = StatsScope.all]) => AdminStats(
    posts: posts,
    comments: comments,
    places: [
      _place('a', rating: 4.5, reviews: 20),
      _place('b', category: 'Núi', rating: 4.9, reviews: 3),
      _place('c', category: 'Núi', rating: 5, reviews: 0),
      _place('d', rating: 5, hidden: true),
      _place('e', rating: 4.5, reviews: 50),
    ],
    scope: scope,
    now: _now,
  );

  group('lọc phân hệ', () {
    test('tất cả gồm cả trả lời bình luận', () {
      final s = stats();
      expect(s.posts, hasLength(4));
      expect(s.comments.map((c) => c.id), ['k1', 'k1r', 'k2', 'k3']);
      expect(s.totalLikes, 15);
      expect(s.postShare.map((x) => (x.label, x.value)), [
        ('Cẩm nang', 2),
        ('Cộng đồng', 2),
      ]);
    });

    test('cẩm nang chỉ lấy bài và bình luận của cẩm nang', () {
      final s = stats(StatsScope.guide);
      expect(s.posts.map((p) => p.id), ['g1', 'g2']);
      expect(s.comments.map((c) => c.id), ['k1', 'k1r']);
      expect(s.postShare.map((x) => (x.label, x.value)), [
        ('Đã xuất bản', 1),
        ('Bản nháp', 1),
      ]);
    });

    test('cộng đồng', () {
      final s = stats(StatsScope.community);
      expect(s.posts.map((p) => p.id), ['c1', 'c2']);
      expect(s.comments.map((c) => c.id), ['k2', 'k3']);
      expect(s.totalLikes, 9);
    });
  });

  group('gom theo ngày', () {
    test('7 ngày tính cả hôm nay, theo createdAt', () {
      final days = stats().daily(7);
      expect(days, hasLength(7));
      expect(days.first.day, DateTime(2026, 11, 21));
      expect(days.last.day, DateTime(2026, 11, 27));
      expect(days.last.posts, 1);
      expect(days.last.comments, 1);
      expect(days[5].posts, 1, reason: 'bài 23:59 hôm qua');
      expect(days[5].comments, 1);
      expect(
        days.fold(0, (s, d) => s + d.posts),
        2,
        reason: 'bài ngày 20/11 nằm ngoài 7 ngày',
      );
    });

    test('30 ngày, bình luận không có ngày bị bỏ qua', () {
      final days = stats().daily(30);
      expect(days.first.day, DateTime(2026, 10, 29));
      expect(days.fold(0, (s, d) => s + d.posts), 4);
      expect(days.fold(0, (s, d) => s + d.comments), 2);
    });
  });

  group('top', () {
    test('bài nhiều lượt thích bỏ bài 0 lượt', () {
      expect(stats().topLikedPosts().map((r) => (r.label, r.value)), [
        ('Bài c1', 9),
        ('Bài g1', 5),
        ('Bài g2', 1),
      ]);
      expect(stats().topLikedPosts(1), hasLength(1));
    });

    test('tác giả gom theo authorId', () {
      expect(stats().topAuthors().map((r) => (r.label, r.value)), [
        ('Admin', 2),
        ('Minh', 2),
      ]);
    });

    test(
      'địa danh: bỏ bị ẩn, bỏ chưa có đánh giá, hoà điểm thì nhiều lượt trước',
      () {
        expect(stats().topRatedPlaces().map((r) => r.label), [
          'Nơi b',
          'Nơi e',
          'Nơi a',
        ]);
      },
    );

    test('địa danh theo loại hình gộp phần dư thành Khác', () {
      final s = AdminStats(
        posts: const [],
        comments: const [],
        places: [
          for (final c in ['A', 'A', 'B', 'C', 'D']) _place(c, category: c),
        ],
      );
      expect(s.placeShare(maxSlices: 3).map((x) => (x.label, x.value)), [
        ('A', 2),
        ('B', 1),
        ('Khác', 2),
      ]);
    });
  });

  test('dữ liệu rỗng không lỗi', () {
    final s = AdminStats(
      posts: const [],
      comments: const [],
      places: const [],
      now: _now,
    );
    expect(s.postShare, isEmpty);
    expect(s.placeShare(), isEmpty);
    expect(s.daily(7).every((d) => d.posts == 0 && d.comments == 0), isTrue);
    expect(s.topLikedPosts(), isEmpty);
    expect(s.topAuthors(), isEmpty);
    expect(s.topRatedPlaces(), isEmpty);
    expect(s.report(), contains('(chưa có dữ liệu)'));
  });

  test('báo cáo có số liệu chính', () {
    final text = stats(StatsScope.community).report();
    expect(text, contains('Phân hệ: Cộng đồng'));
    expect(text, contains('Bài viết: 2 · Bình luận: 2 · Lượt thích: 9'));
    expect(text, contains('1. Bài c1 — 9 lượt thích'));
    expect(text, contains('27/11/2026'));
  });

  test('lời chào theo giờ', () {
    expect(adminGreeting(DateTime(2026, 1, 1, 7)), 'Chào buổi sáng');
    expect(adminGreeting(DateTime(2026, 1, 1, 12)), 'Chào buổi chiều');
    expect(adminGreeting(DateTime(2026, 1, 1, 19)), 'Chào buổi tối');
    expect(adminGreeting(DateTime(2026, 1, 1, 2)), 'Chào buổi tối');
  });
}
