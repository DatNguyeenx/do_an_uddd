import 'package:do_an/models/post.dart';
import 'package:do_an/provider/admin_provider.dart';
import 'package:do_an/provider/comment_provider.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late PlaceProvider places;
  late PostProvider posts;
  late CommentProvider comments;
  late AdminProvider admin;

  setUp(() {
    places = PlaceProvider();
    posts = PostProvider();
    comments = CommentProvider();
    admin = AdminProvider(places: places, posts: posts, comments: comments);
  });

  tearDown(() => admin.dispose());

  AdminRecord row(String section, String title) =>
      admin.of(section).firstWhere((r) => r.title == title);

  test('thêm địa danh trong admin hiện ở phía người dùng', () {
    admin.save('Địa danh', null, {
      'Tên': 'Hòn Sơn',
      'Tỉnh/thành': 'An Giang',
      'Loại hình': 'Biển đảo',
      'Địa chỉ': 'Đặc khu Kiên Hải',
      'Mô tả': 'Đảo hoang sơ',
      'Vĩ độ': '15.38',
      'Kinh độ': '109.12',
      'Ảnh': '',
      'Trạng thái': 'Đang hiển thị',
    });
    final created = places.search(query: 'hon son').single;
    expect(created.address, 'Đặc khu Kiên Hải');
    expect(created.lat, 15.38);
    expect(admin.of('Địa danh').first.title, 'Hòn Sơn');
  });

  test('sửa và ẩn địa danh phản ánh sang PlaceProvider', () {
    final halong = row('Địa danh', 'Vịnh Hạ Long');
    admin.save('Địa danh', halong, {...halong.values, 'Tên': 'Vịnh Hạ Long mới'});
    expect(places.byId(halong.id)!.name, 'Vịnh Hạ Long mới');

    admin.toggle(row('Địa danh', 'Vịnh Hạ Long mới'));
    expect(places.byId(halong.id)!.isHidden, isTrue);
    expect(places.visiblePlaces.any((p) => p.id == halong.id), isFalse);
  });

  test('bỏ trống toạ độ thì xoá toạ độ', () {
    final halong = row('Địa danh', 'Vịnh Hạ Long');
    admin.save('Địa danh', halong, {...halong.values, 'Vĩ độ': '', 'Kinh độ': ''});
    expect(places.byId(halong.id)!.hasCoordinates, isFalse);
  });

  test('đổi tên loại hình cập nhật địa danh và chặn xoá khi còn liên kết', () {
    final bien = row('Loại hình', 'Biển đảo');
    expect(admin.isLinked('Loại hình', bien), isTrue);
    admin.save('Loại hình', bien, {'Tên': 'Biển', 'Mô tả': ''});
    expect(places.search(category: 'Biển'), isNotEmpty);
    expect(places.search(category: 'Biển đảo'), isEmpty);
  });

  test('bài viết nháp/ẩn không hiện với người dùng', () {
    expect(posts.articles.any((p) => p.id == '4'), isFalse, reason: 'bản nháp mẫu');

    final first = row('Bài viết', posts.articles.first.title);
    admin.toggle(first, on: 'Đã xuất bản', off: 'Đã ẩn');
    expect(posts.byId(first.id)!.status, PostStatus.hidden);
    expect(posts.articles.any((p) => p.id == first.id), isFalse);
  });

  test('thêm bài viết với nhiều danh mục', () {
    admin.save('Bài viết', null, {
      'Tiêu đề': 'Bài mới',
      'Tác giả': 'Admin',
      'Danh mục': 'Ẩm thực, Kinh nghiệm',
      'Mô tả ngắn': 'Tóm tắt',
      'Nội dung': 'Nội dung',
      'Ảnh': '',
      'Ngày cập nhật': '',
      'Trạng thái': 'Đã xuất bản',
    });
    final post = posts.articles.firstWhere((p) => p.title == 'Bài mới');
    expect(post.categories, ['Ẩm thực', 'Kinh nghiệm']);
    expect(post.updatedLabel, isNotEmpty);
  });

  test('xoá bài viết xoá luôn bình luận', () {
    expect(comments.getCommentCount('1'), greaterThan(0));
    admin.remove('Bài viết', row('Bài viết', posts.byId('1')!.title));
    expect(posts.byId('1'), isNull);
    expect(comments.getCommentCount('1'), 0);
  });

  test('xoá đánh giá trong admin tính lại điểm địa danh', () {
    final review = admin.of('Đánh giá').first;
    final place = places.byId(places.reviews.first.placeId)!;
    final before = places.reviewCountOf(place);
    admin.remove('Đánh giá', review);
    expect(places.reviewCountOf(place), before - 1);
    expect(admin.of('Đánh giá').any((r) => r.id == review.id), isFalse);
  });

  test('ẩn bài cộng đồng thì người dùng không thấy, admin vẫn thấy', () {
    final post = posts.communityPosts.first;
    final record = admin.of('Cộng đồng').firstWhere((r) => r.id == post.id);
    expect(record.status, 'Đang hiển thị');

    admin.toggle(record);
    expect(posts.communityPosts.any((p) => p.id == post.id), isFalse);
    expect(admin.of('Cộng đồng').firstWhere((r) => r.id == post.id).status, 'Đã ẩn');

    admin.toggle(admin.of('Cộng đồng').firstWhere((r) => r.id == post.id));
    expect(posts.communityPosts.any((p) => p.id == post.id), isTrue);
  });

  test('xoá bài cộng đồng xoá luôn bình luận', () {
    final post = posts.communityPosts.first;
    comments.addComment(postId: post.id, content: 'Bình luận vi phạm');
    final record = admin.of('Cộng đồng').firstWhere((r) => r.id == post.id);
    expect(record.values['Bình luận'], '1');

    admin.remove('Cộng đồng', record);
    expect(posts.byId(post.id), isNull);
    expect(comments.getCommentCount(post.id), 0);
  });

  test('khoá tài khoản đổi trạng thái', () {
    final account = admin.of('Tài khoản')[1];
    admin.toggle(account, on: 'Hoạt động', off: 'Đã khóa');
    expect(admin.of('Tài khoản')[1].status, 'Đã khóa');
  });

  test('admin được thông báo khi dữ liệu người dùng thay đổi', () {
    var notified = 0;
    admin.addListener(() => notified++);
    places.addReview(placeId: '1', author: 'x', stars: 5, content: 'Tuyệt vời lắm');
    expect(notified, 1);
  });
}
