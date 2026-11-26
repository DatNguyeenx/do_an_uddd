import 'package:do_an/models/app_notification.dart';
import 'package:do_an/models/post.dart';
import 'package:do_an/models/review.dart';
import 'package:do_an/provider/comment_provider.dart';
import 'package:do_an/provider/notification_provider.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:do_an/services/remote_store.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  group('NotificationProvider trong bộ nhớ', () {
    late NotificationProvider notifications;
    late PostProvider posts;
    late Post post;

    setUp(() {
      notifications = NotificationProvider();
      posts = PostProvider(seedCommunity: false, notifications: notifications);
      notifications.bindUser('lan', name: 'Lan');
      post = posts.addCommunityPost(
        author: 'Lan',
        authorId: 'lan',
        title: 'Đi Hà Giang',
        content: 'Nên đi mùa tam giác mạch',
        category: 'Kinh nghiệm',
      );
    });

    test('không tự gửi thông báo cho chính mình', () {
      posts.toggleLike(post.id);
      expect(notifications.items, isEmpty);
      expect(notifications.unreadCount, 0);
    });

    test('khách không gửi được thông báo', () {
      notifications.bindUser(null);
      posts.toggleLike(post.id);
      notifications.bindUser('lan', name: 'Lan');
      expect(notifications.items, isEmpty);
    });

    test('thích rồi bỏ thích liên tục chỉ tạo một thông báo', () {
      notifications.bindUser('binh', name: 'Bình');
      for (var i = 0; i < 5; i++) {
        posts.toggleLike(post.id);
      }
      notifications.bindUser('lan', name: 'Lan');

      expect(notifications.items, hasLength(1));
      final n = notifications.items.single;
      expect(n.type, NotificationType.postLike);
      expect(n.actorId, 'binh');
      expect(n.title, 'Bình đã thích bài viết của bạn');
      expect(n.targetType, NotificationTarget.post);
      expect(n.targetId, post.id);
      expect(notifications.unreadCount, 1);
    });

    test('markRead, markAllRead và delete', () {
      final comments = CommentProvider(notifications: notifications)
        ..setCurrentAuthor('Lan', authorId: 'lan')
        ..addComment(postId: post.id, content: 'Ai đi cùng không?');
      final mine = comments.getCommentsByPostId(post.id).single;

      notifications.bindUser('binh', name: 'Bình');
      comments.setCurrentAuthor('Bình', authorId: 'binh');
      posts.toggleLike(post.id);
      comments.toggleLikeComment(mine.id);
      comments.addComment(postId: post.id, content: 'Mình đi!', parentId: mine.id);
      notifications.bindUser('lan', name: 'Lan');

      expect(notifications.unreadCount, 3);
      final reply = notifications.items
          .firstWhere((n) => n.type == NotificationType.commentReply);
      expect(reply.postId, post.id);
      expect(reply.message, 'Mình đi!');

      notifications.markRead(reply.id);
      expect(notifications.unreadCount, 2);
      notifications.markAllRead();
      expect(notifications.unreadCount, 0);
      notifications.delete(reply.id);
      expect(notifications.items, hasLength(2));
    });

    test('admin ẩn bài cộng đồng và đánh giá thì tác giả được báo', () {
      final places = PlaceProvider(
        notifications: notifications,
        reviews: [
          Review(
            id: '1_lan',
            placeId: '1',
            author: 'Lan',
            authorId: 'lan',
            stars: 1,
            content: 'Tệ',
            createdAt: DateTime(2026, 11, 1),
          ),
        ],
      );
      notifications.bindUser('admin', name: 'Quản trị viên');
      posts.setStatus(post.id, PostStatus.hidden);
      posts.setStatus(post.id, PostStatus.published);
      posts.setStatus(post.id, PostStatus.hidden);
      places.setReviewHidden('1_lan', true);
      notifications.bindUser('lan', name: 'Lan');

      final hidden = notifications.items;
      expect(hidden, hasLength(2));
      expect(hidden.every((n) => n.type == NotificationType.contentHidden),
          isTrue);
      expect(
        hidden.map((n) => n.title),
        containsAll(['Bài viết của bạn đã bị ẩn', 'Đánh giá của bạn đã bị ẩn']),
      );
      expect(
        hidden.firstWhere((n) => n.targetType == NotificationTarget.place)
            .targetId,
        '1',
      );
    });
  });

  group('NotificationProvider với Firestore', () {
    late FakeFirebaseFirestore db;
    late RemoteStore store;

    setUp(() {
      db = FakeFirebaseFirestore();
      store = FirestoreStore(db);
    });

    test('ghi vào users/{uid}/notifications, chống trùng, đánh dấu đã đọc',
        () async {
      final binh = NotificationProvider(store: store)
        ..bindUser('binh', name: 'Bình');
      final posts = PostProvider(store: store, notifications: binh);
      addTearDown(binh.dispose);
      addTearDown(posts.dispose);
      await db.collection('posts').doc('c1').set({
        'title': 'Bài của Lan',
        'content': 'Nội dung',
        'author': 'Lan',
        'authorId': 'lan',
        'isCommunity': true,
        'status': 'published',
        'likeCount': 0,
        'likedBy': <String>[],
      });
      await settle();

      posts.bindUser('binh');
      for (var i = 0; i < 4; i++) {
        posts.toggleLike('c1');
      }
      posts.bindUser('lan');
      binh.bindUser('lan', name: 'Lan');
      posts.toggleLike('c1');
      await settle();

      final docs = await db.collection('users/lan/notifications').get();
      expect(docs.docs, hasLength(1));
      expect(docs.docs.single.id, 'post_like_c1_binh');
      expect(docs.docs.single.data()['read'], isFalse);
      expect(docs.docs.single.data()['actorName'], 'Bình');

      final lan = NotificationProvider(store: store)..bindUser('lan');
      addTearDown(lan.dispose);
      await settle();
      expect(lan.unreadCount, 1);
      expect(lan.items.single.type, NotificationType.postLike);

      lan.markAllRead();
      await settle();
      expect(lan.unreadCount, 0);
      final read = await db
          .collection('users/lan/notifications')
          .doc('post_like_c1_binh')
          .get();
      expect(read.data()!['read'], isTrue);

      lan.delete('post_like_c1_binh');
      await settle();
      expect(lan.items, isEmpty);
      expect(
        (await db.collection('users/lan/notifications').get()).docs,
        isEmpty,
      );
    });

    test('trả lời bình luận báo cho người viết bình luận gốc', () async {
      final notifications = NotificationProvider(store: store)
        ..bindUser('binh', name: 'Bình');
      final comments = CommentProvider(store: store, notifications: notifications)
        ..setCurrentAuthor('Bình', authorId: 'binh');
      addTearDown(notifications.dispose);
      addTearDown(comments.dispose);
      await db.collection('comments').doc('k1').set({
        'postId': 'c1',
        'author': 'Lan',
        'authorId': 'lan',
        'content': 'Hay',
        'likeCount': 0,
        'likedBy': <String>[],
      });
      await settle();

      comments.addComment(postId: 'c1', content: 'Cảm ơn', parentId: 'k1');
      await settle();

      final docs = await db.collection('users/lan/notifications').get();
      final data = docs.docs.single.data();
      expect(data['type'], 'comment_reply');
      expect(data['targetType'], 'comment');
      expect(data['postId'], 'c1');
      expect(data['message'], 'Cảm ơn');
      expect(
        (await db.collection('users/binh/notifications').get()).docs,
        isEmpty,
      );
    });
  });
}
