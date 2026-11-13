import 'package:do_an/models/account.dart';
import 'package:do_an/provider/account_provider.dart';
import 'package:do_an/provider/admin_provider.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AccountProvider accounts;

  setUp(() => accounts = AccountProvider());

  test('mặc định là khách', () {
    expect(accounts.isGuest, isTrue);
    expect(accounts.isAdmin, isFalse);
  });

  test('đăng nhập đúng, sai mật khẩu, tài khoản bị khoá', () {
    expect(accounts.signIn('demo@vietdi.vn', 'sai'), SignInResult.wrongCredentials);
    expect(accounts.signIn('khongco@vietdi.vn', '123456'), SignInResult.wrongCredentials);
    expect(accounts.signIn('thanhvien4@example.com', '123456'), SignInResult.locked);
    expect(accounts.isGuest, isTrue);

    expect(
      accounts.signIn('  DEMO@vietdi.vn ', '123456'),
      SignInResult.success,
      reason: 'email không phân biệt hoa thường, bỏ khoảng trắng',
    );
    expect(accounts.current!.name, 'Nguyễn Văn X');
    expect(accounts.isAdmin, isFalse);

    accounts.signOut();
    expect(accounts.isGuest, isTrue);
    expect(accounts.signIn('admin@vietdi.vn', 'admin123'), SignInResult.success);
    expect(accounts.isAdmin, isTrue);
  });

  test('đăng ký: email trùng bị từ chối, thành công thì đăng nhập luôn', () {
    expect(
      accounts.register(name: 'A', email: 'Demo@VietDi.vn', password: '123456'),
      isNull,
    );
    final created = accounts.register(
      name: '  Lan Anh ',
      email: 'lananh@vietdi.vn',
      password: 'matkhau',
    );
    expect(created, isNotNull);
    expect(created!.name, 'Lan Anh');
    expect(created.role, AccountRole.member);
    expect(accounts.current?.id, created.id);

    accounts.signOut();
    expect(accounts.signIn('lananh@vietdi.vn', 'matkhau'), SignInResult.success);
  });

  test('khoá tài khoản thì không đăng nhập được; không khoá được admin', () {
    final demo = accounts.byEmail('demo@vietdi.vn')!;
    accounts.setLocked(demo.id, true);
    expect(accounts.signIn('demo@vietdi.vn', '123456'), SignInResult.locked);
    accounts.setLocked(demo.id, false);
    expect(accounts.signIn('demo@vietdi.vn', '123456'), SignInResult.success);

    final admin = accounts.byEmail('admin@vietdi.vn')!;
    accounts.setLocked(admin.id, true);
    expect(accounts.byId(admin.id)!.isLocked, isFalse);
  });

  test('sửa hồ sơ không được dùng email của tài khoản khác', () {
    final demo = accounts.byEmail('demo@vietdi.vn')!;
    expect(
      accounts.updateInfo(demo.id, name: 'X', email: 'admin@vietdi.vn', phone: ''),
      isFalse,
    );
    expect(
      accounts.updateInfo(demo.id, name: 'Tên mới', email: 'moi@vietdi.vn', phone: '090'),
      isTrue,
    );
    expect(accounts.signIn('moi@vietdi.vn', '123456'), SignInResult.success);
    expect(accounts.current!.name, 'Tên mới');
  });

  test('admin khoá tài khoản qua AdminProvider', () {
    final admin = AdminProvider(
      places: PlaceProvider(),
      posts: PostProvider(),
      accounts: accounts,
    );
    addTearDown(admin.dispose);

    final row = admin
        .of('Tài khoản')
        .firstWhere((r) => r.values['Email'] == 'demo@vietdi.vn');
    expect(row.status, 'Hoạt động');
    admin.toggle(row, on: 'Hoạt động', off: 'Đã khóa');
    expect(accounts.signIn('demo@vietdi.vn', '123456'), SignInResult.locked);
    expect(
      admin.of('Tài khoản').firstWhere((r) => r.id == row.id).status,
      'Đã khóa',
    );
  });
}
