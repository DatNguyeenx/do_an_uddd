import '../models/account.dart';

export '../models/account.dart';

/// Tài khoản demo. Đăng nhập thử:
/// - Thành viên: demo@vietdi.vn / 123456
/// - Quản trị:   admin@vietdi.vn / admin123
/// - Bị khoá:    thanhvien4@example.com / 123456
final List<Account> sampleAccounts = [
  Account(
    id: 'admin',
    name: 'Quản trị viên',
    email: 'admin@vietdi.vn',
    password: 'admin123',
    role: AccountRole.admin,
    joinedAt: DateTime(2026, 8, 1),
  ),
  Account(
    id: 'demo',
    name: 'Nguyễn Văn X',
    email: 'demo@vietdi.vn',
    password: '123456',
    phone: '0936 363 636',
    joinedAt: DateTime(2026, 8, 2),
  ),
  for (var i = 1; i <= 8; i++)
    Account(
      id: 'member$i',
      name: ['Nguyễn An', 'Trần Bình', 'Lê Chi', 'Phạm Duy'][i % 4],
      email: 'thanhvien$i@example.com',
      password: '123456',
      joinedAt: DateTime(2026, 8, (i % 9) + 2),
      isLocked: i == 4,
    ),
];
