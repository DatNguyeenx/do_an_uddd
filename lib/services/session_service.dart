import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/account_provider.dart';
import '../provider/checkin_provider.dart';
import '../provider/comment_provider.dart';
import '../provider/place_provider.dart';
import '../provider/post_provider.dart';
import '../provider/profile_provider.dart';

/// Phiên đăng nhập dùng chung cho người dùng và admin.
///
/// Hiện là tài khoản demo trong bộ nhớ ([AccountProvider]); khi tích hợp
/// Firebase Auth chỉ cần đổi phần bên trong các hàm này.
class SessionService {
  /// Đăng nhập; thành công thì nạp hồ sơ và chuyển tới trang quản trị (admin)
  /// hoặc trang chủ (thành viên).
  static SignInResult signIn(
    BuildContext context, {
    required String email,
    required String password,
  }) {
    final accounts = context.read<AccountProvider>();
    final result = accounts.signIn(email, password);
    if (result == SignInResult.success) {
      _startSession(context);
      Navigator.of(context).pushNamedAndRemoveUntil(
        accounts.isAdmin ? '/admin' : '/home',
        (_) => false,
      );
    }
    return result;
  }

  /// Đăng ký thành viên mới và đăng nhập luôn. Trả về `false` nếu email đã
  /// được dùng.
  static bool register(
    BuildContext context, {
    required String name,
    required String email,
    required String password,
  }) {
    final account = context
        .read<AccountProvider>()
        .register(name: name, email: email, password: password);
    if (account == null) return false;
    _startSession(context);
    Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
    return true;
  }

  /// Vào app với tư cách khách: chỉ xem, không lưu/đánh giá/đăng bài.
  static void continueAsGuest(BuildContext context) {
    context.read<AccountProvider>().signOut();
    _startSession(context);
    Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
  }

  static void _startSession(BuildContext context) {
    final account = context.read<AccountProvider>().current;
    final profile = context.read<ProfileProvider>()..loadAccount(account);
    context.read<CommentProvider>().setCurrentAuthor(profile.name);
  }

  /// Xoá dữ liệu gắn với phiên (yêu thích, lượt thích/lưu bài, check-in),
  /// trở về khách rồi quay lại màn hình đăng nhập. Bài đăng, bình luận và
  /// đánh giá đã gửi được giữ.
  static void signOut(BuildContext context) {
    context.read<PlaceProvider>().clearSession();
    context.read<PostProvider>().clearSession();
    context.read<CheckInProvider>().clear();
    context.read<AccountProvider>().signOut();
    _startSession(context);
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
  }

  /// Trả về `true` nếu đã đăng nhập. Nếu là khách thì hỏi có muốn đăng nhập
  /// không và trả về `false` (thao tác bị huỷ).
  static bool requireLogin(BuildContext context, {String? action}) {
    if (!context.read<ProfileProvider>().isGuest) return true;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.lock_outline),
        title: const Text('Cần đăng nhập'),
        content: Text(
          'Bạn cần đăng nhập để ${action ?? 'dùng chức năng này'}.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Để sau'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              Navigator.of(context).pushNamed('/login');
            },
            child: const Text('Đăng nhập'),
          ),
        ],
      ),
    );
    return false;
  }
}
