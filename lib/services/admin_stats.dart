import '../models/comment.dart';
import '../models/place.dart';
import '../models/post.dart';
import '../utils/text_utils.dart';

/// Phân hệ bài viết để lọc thống kê.
enum StatsScope {
  all('Tất cả'),
  guide('Cẩm nang'),
  community('Cộng đồng');

  const StatsScope(this.label);
  final String label;

  bool includes(Post post) => switch (this) {
    StatsScope.all => true,
    StatsScope.guide => !post.isCommunity,
    StatsScope.community => post.isCommunity,
  };
}

class StatsSlice {
  const StatsSlice(this.label, this.value);
  final String label;
  final int value;
}

class DailyCount {
  const DailyCount(this.day, this.posts, this.comments);
  final DateTime day;
  final int posts;
  final int comments;
}

class RankedItem {
  const RankedItem(this.label, this.value, {this.detail = ''});
  final String label;
  final num value;
  final String detail;
}

/// Lời chào ở trang tổng quan admin theo giờ trong ngày.
String adminGreeting(DateTime now) {
  final h = now.hour;
  if (h >= 4 && h < 12) return 'Chào buổi sáng';
  if (h >= 12 && h < 18) return 'Chào buổi chiều';
  return 'Chào buổi tối';
}

/// Số liệu cho tab Thống kê. Chỉ đọc danh sách có sẵn trong các provider nên
/// test được mà không cần Firestore.
class AdminStats {
  AdminStats({
    required List<Post> posts,
    required List<Comment> comments,
    required List<Place> places,
    this.scope = StatsScope.all,
    double Function(Place)? ratingOf,
    int Function(Place)? reviewCountOf,
    DateTime? now,
  }) : _places = places,
       _ratingOf = ratingOf ?? ((p) => p.rating),
       _reviewCountOf = reviewCountOf ?? ((p) => p.reviewCount),
       now = now ?? DateTime.now() {
    this.posts = posts.where(scope.includes).toList(growable: false);
    final inScope = {for (final p in this.posts) p.id};
    final known = {for (final p in posts) p.id};
    this.comments = _flatten(comments)
        .where(
          (c) =>
              inScope.contains(c.postId) ||
              (scope == StatsScope.all && !known.contains(c.postId)),
        )
        .toList(growable: false);
  }

  final StatsScope scope;
  final DateTime now;
  final List<Place> _places;
  final double Function(Place) _ratingOf;
  final int Function(Place) _reviewCountOf;

  late final List<Post> posts;

  /// Gồm cả trả lời; CommentProvider chỉ giữ bình luận gốc, trả lời nằm trong
  /// `replies`.
  late final List<Comment> comments;

  int get totalLikes => posts.fold(0, (sum, p) => sum + p.likeCount);

  static List<Comment> _flatten(List<Comment> roots) {
    final seen = <String>{};
    final out = <Comment>[];
    void walk(Comment c) {
      if (seen.add(c.id)) out.add(c);
      c.replies.forEach(walk);
    }

    roots.forEach(walk);
    return out;
  }

  /// "Tất cả": bài theo phân hệ. Lọc một phân hệ thì chia theo trạng thái.
  List<StatsSlice> get postShare {
    final List<StatsSlice> slices;
    if (scope == StatsScope.all) {
      final community = posts.where((p) => p.isCommunity).length;
      slices = [
        StatsSlice(StatsScope.guide.label, posts.length - community),
        StatsSlice(StatsScope.community.label, community),
      ];
    } else {
      slices = [
        for (final s in PostStatus.values)
          StatsSlice(s.label, posts.where((p) => p.status == s).length),
      ];
    }
    return slices.where((s) => s.value > 0).toList(growable: false);
  }

  /// Địa danh đang hiển thị theo loại hình; quá [maxSlices] thì gộp phần còn
  /// lại thành "Khác".
  List<StatsSlice> placeShare({int maxSlices = 5}) {
    final counts = <String, int>{};
    for (final p in _places.where((p) => !p.isHidden)) {
      final name = p.category.trim().isEmpty ? 'Chưa phân loại' : p.category;
      counts[name] = (counts[name] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) {
        final byCount = b.value.compareTo(a.value);
        return byCount != 0 ? byCount : a.key.compareTo(b.key);
      });
    if (sorted.length <= maxSlices) {
      return [for (final e in sorted) StatsSlice(e.key, e.value)];
    }
    final head = sorted.take(maxSlices - 1);
    final rest = sorted.skip(maxSlices - 1).fold(0, (s, e) => s + e.value);
    return [
      for (final e in head) StatsSlice(e.key, e.value),
      StatsSlice('Khác', rest),
    ];
  }

  /// Bài và bình luận mới theo ngày, [days] ngày gần nhất tính cả hôm nay,
  /// ngày cũ trước.
  List<DailyCount> daily(int days) {
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(today.year, today.month, today.day - days + 1);
    final postCounts = List.filled(days, 0);
    final commentCounts = List.filled(days, 0);

    int? indexOf(DateTime? at) {
      if (at == null) return null;
      final day = DateTime(at.year, at.month, at.day);
      if (day.isBefore(start) || day.isAfter(today)) return null;
      // Đếm theo lịch chứ không theo Duration để không lệch khi đổi giờ.
      final i = DateTime.utc(
        day.year,
        day.month,
        day.day,
      ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
      return i;
    }

    for (final p in posts) {
      final i = indexOf(p.createdAt);
      if (i != null) postCounts[i]++;
    }
    for (final c in comments) {
      final i = indexOf(c.createdAt);
      if (i != null) commentCounts[i]++;
    }
    return [
      for (var i = 0; i < days; i++)
        DailyCount(
          DateTime(start.year, start.month, start.day + i),
          postCounts[i],
          commentCounts[i],
        ),
    ];
  }

  List<RankedItem> topLikedPosts([int n = 5]) {
    final sorted = posts.where((p) => p.likeCount > 0).toList()
      ..sort((a, b) {
        final byLikes = b.likeCount.compareTo(a.likeCount);
        return byLikes != 0 ? byLikes : b.createdAt.compareTo(a.createdAt);
      });
    return [
      for (final p in sorted.take(n))
        RankedItem(p.title, p.likeCount, detail: p.author),
    ];
  }

  /// Gom theo `authorId`, bài mẫu không có thì gom theo tên.
  List<RankedItem> topAuthors([int n = 5]) {
    final names = <String, String>{};
    final counts = <String, int>{};
    for (final p in posts) {
      final name = p.author.trim();
      if (name.isEmpty && p.authorId == null) continue;
      final key = p.authorId ?? 'name:$name';
      names.putIfAbsent(key, () => name.isEmpty ? 'Ẩn danh' : name);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final keys = counts.keys.toList()
      ..sort((a, b) {
        final byCount = counts[b]!.compareTo(counts[a]!);
        return byCount != 0 ? byCount : names[a]!.compareTo(names[b]!);
      });
    return [for (final k in keys.take(n)) RankedItem(names[k]!, counts[k]!)];
  }

  /// Bỏ địa danh bị ẩn và địa danh chưa có lượt đánh giá nào.
  List<RankedItem> topRatedPlaces([int n = 5]) {
    final rated =
        [
          for (final p in _places)
            if (!p.isHidden && _reviewCountOf(p) > 0)
              (place: p, rating: _ratingOf(p), count: _reviewCountOf(p)),
        ]..sort((a, b) {
          final byRating = b.rating.compareTo(a.rating);
          return byRating != 0 ? byRating : b.count.compareTo(a.count);
        });
    return [
      for (final r in rated.take(n))
        RankedItem(
          r.place.name,
          r.rating,
          detail: '${r.place.location} · ${r.count} đánh giá',
        ),
    ];
  }

  /// Tóm tắt dạng chữ để admin dán vào báo cáo.
  String report({int days = 7}) {
    final series = daily(days);
    final newPosts = series.fold(0, (s, d) => s + d.posts);
    final newComments = series.fold(0, (s, d) => s + d.comments);
    final buf = StringBuffer()
      ..writeln('BÁO CÁO THỐNG KÊ VIỆT ĐI — ${formatDate(now)}')
      ..writeln('Phân hệ: ${scope.label}')
      ..writeln(
        'Bài viết: ${posts.length} · Bình luận: ${comments.length} · '
        'Lượt thích: $totalLikes',
      )
      ..writeln(
        'Địa danh đang hiển thị: '
        '${_places.where((p) => !p.isHidden).length}/${_places.length}',
      )
      ..writeln(
        '$days ngày qua: $newPosts bài mới, $newComments bình luận mới',
      );

    void section(String title, List<RankedItem> items, String unit) {
      buf.writeln();
      buf.writeln(title);
      if (items.isEmpty) {
        buf.writeln('  (chưa có dữ liệu)');
        return;
      }
      for (var i = 0; i < items.length; i++) {
        buf.writeln('  ${i + 1}. ${items[i].label} — ${items[i].value} $unit');
      }
    }

    section('Top bài nhiều lượt thích', topLikedPosts(), 'lượt thích');
    section('Top tác giả', topAuthors(), 'bài');
    section('Top địa danh đánh giá cao', topRatedPlaces(), 'điểm');
    return buf.toString().trimRight();
  }
}
