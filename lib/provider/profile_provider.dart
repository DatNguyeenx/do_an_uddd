import 'package:flutter/foundation.dart';

/// Hồ sơ mẫu trong bộ nhớ. Đây không phải xác thực Firebase.
class ProfileProvider extends ChangeNotifier {
  /// Định danh của người dùng đang dùng app. Dùng để biết bài viết / đánh giá
  /// nào là "của tôi". Sẽ thay bằng Firebase UID khi tích hợp xác thực.
  static const String localUserId = 'local-user';

  String get userId => localUserId;

  String name = 'Nguyễn Văn X';
  String username = 'nvx_36';
  String email = 'user@example.com';
  String phone = '0936 363 636';
  String? avatarUrl;

  void setDemoEmail(String value) {
    email = value;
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
