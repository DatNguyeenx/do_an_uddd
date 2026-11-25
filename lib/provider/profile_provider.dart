import 'package:flutter/foundation.dart';

import '../models/account.dart';

/// Hồ sơ của người đang dùng app, nạp từ tài khoản khi đăng nhập
/// (xem `SessionService`). Khi chưa đăng nhập ([isGuest]) [userId] là `null`.
class ProfileProvider extends ChangeNotifier {
  static const guestName = 'Khách';

  String? userId;
  String name = guestName;
  String username = '';
  String email = '';
  String phone = '';
  String? avatarUrl;

  bool get isGuest => userId == null;

  /// Nạp hồ sơ từ [account]; truyền `null` để trở về trạng thái khách.
  void loadAccount(Account? account) {
    userId = account?.id;
    name = account?.name ?? guestName;
    email = account?.email ?? '';
    phone = account?.phone ?? '';
    username = account == null ? '' : account.email.split('@').first;
    final avatar = account?.avatarUrl ?? '';
    avatarUrl = avatar.isEmpty ? null : avatar;
    notifyListeners();
  }

  void update({
    required String name,
    required String username,
    required String email,
    required String phone,
    required String? avatarUrl,
  }) {
    this.name = name;
    this.username = username;
    this.email = email;
    this.phone = phone;
    this.avatarUrl = avatarUrl;
    notifyListeners();
  }
}
