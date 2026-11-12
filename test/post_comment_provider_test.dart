import 'package:do_an/provider/comment_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PostProvider', () {
    test('bài cộng đồng mới có authorId và đổi tên theo authorId', () {
      final posts = PostProvider(seedCommunity: false);
      final post = posts.addCommunityPost(
        author: 'Tên cũ',
        authorId: 'me',
        title: '  Tiêu đề  ',
        content: 'Nội dung',
        category: 'Hỏi đáp',
      );
      expect(post.title, 'Tiêu đề');
      expect(posts.communityPosts.single.authorId, 'me');

      posts.renameAuthor('me', 'Tên mới');
      expect(posts.communityPosts.single.author, 'Tên mới');
    });

    test('clearSession bỏ thích và bỏ lưu', () {
      final posts = PostProvider();
      final id = posts.articles.first.id;
      final likes = posts.byId(id)!.likeCount;
      posts.toggleLike(id);
      posts.toggleBookmark(id);
      posts.clearSession();
      expect(posts.byId(id)!.isLiked, isFalse);
      expect(posts.byId(id)!.isBookMarked, isFalse);
      expect(posts.byId(id)!.likeCount, likes);
    });
  });

  group('CommentProvider', () {
    test('đếm cả trả lời lồng nhiều cấp', () {
      final comments = CommentProvider();
      final before = comments.getCommentCount('5');
      comments.addComment(postId: '5', content: 'Gốc');
      final root = comments.getCommentsByPostId('5').first;
      comments.addComment(postId: '5', content: 'Trả lời', parentId: root.id);
      final reply = root.replies.single;
      comments.addComment(postId: '5', content: 'Trả lời cấp 2', parentId: reply.id);
      expect(comments.getCommentCount('5'), before + 3);
    });
  });
}
