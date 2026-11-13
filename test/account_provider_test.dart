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

  test('đăng nhập đúng, sai mật khẩu, tài khoản bị khoá', () async {
    expect(await accounts.signIn('demo@vietdi.vn', 'sai'),
        SignInResult.wrongCredentials);
    expect(await accounts.signIn('khongco@vietdi.vn', '123456'),
        SignInResult.wrongCredentials);
    expect(await accounts.signIn('thanhvien4@example.com', '123456'),
        SignInResult.locked);
    expect(accounts.isGuest, isTrue);

    expect(
      await accounts.signIn('  DEMO@vietdi.vn ', '123456'),
      SignInResult.success,
      reason: 'email không phân biệt hoa thường, bỏ khoảng trắng',
    );
    expect(accounts.current!.name, 'Nguyễn Văn X');
    expect(accounts.isAdmin, isFalse);

    await accounts.signOut();
    expect(accounts.isGuest, isTrue);
    expect(await accounts.signIn('admin@vietdi.vn', 'admin123'),
        SignInResult.success);
    expect(accounts.isAdmin, isTrue);
  });

  test('đăng ký: email trùng bị từ chối, thành công thì đăng nhập luôn',
      () async {
    expect(
      await accounts.register(
          name: 'A', email: 'Demo@VietDi.vn', password: '123456'),
      RegisterResult.emailInUse,
    );
    expect(
      await accounts.register(name: 'A', email: 'a@vietdi.vn', password: '123'),
      RegisterResult.weakPassword,
    );
    expect(
      await accounts.register(
        name: '  Lan Anh ',
        email: 'lananh@vietdi.vn',
        password: 'matkhau',
      ),
      RegisterResult.success,
    );
    expect(accounts.current!.name, 'Lan Anh');
    expect(accounts.current!.role, AccountRole.member);

    await accounts.signOut();
    expect(await accounts.signIn('lananh@vietdi.vn', 'matkhau'),
        SignInResult.success);
  });

  test('khoá tài khoản thì không đăng nhập được; không khoá được admin',
      () async {
    final demo = accounts.byEmail('demo@vietdi.vn')!;
    await accounts.setLocked(demo.id, true);
    expect(await accounts.signIn('demo@vietdi.vn', '123456'),
        SignInResult.locked);
    await accounts.setLocked(demo.id, false);
    expect(await accounts.signIn('demo@vietdi.vn', '123456'),
        SignInResult.success);

    final admin = accounts.byEmail('admin@vietdi.vn')!;
    await accounts.setLocked(admin.id, true);
    expect(accounts.byId(admin.id)!.isLocked, isFalse);
  });

  test('sửa hồ sơ không được dùng email của tài khoản khác', () async {
    final demo = accounts.byEmail('demo@vietdi.vn')!;
    expect(
      await accounts.updateInfo(demo.id,
          name: 'X', email: 'admin@vietdi.vn', phone: ''),
      isFalse,
    );
    expect(
      await accounts.updateInfo(demo.id,
          name: 'Tên mới', email: 'moi@vietdi.vn', phone: '090'),
      isTrue,
    );
    expect(await accounts.signIn('moi@vietdi.vn', '123456'),
        SignInResult.success);
    expect(accounts.current!.name, 'Tên mới');
  });

  test('bản demo không gửi email đặt lại mật khẩu', () async {
    expect(await accounts.sendPasswordReset('demo@vietdi.vn'),
        ResetResult.unsupported);
  });

  test('admin khoá tài khoản qua AdminProvider', () async {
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
    await Future<void>.delayed(Duration.zero);
    expect(await accounts.signIn('demo@vietdi.vn', '123456'),
        SignInResult.locked);
    expect(
      admin.of('Tài khoản').firstWhere((r) => r.id == row.id).status,
      'Đã khóa',
    );
  });
}
