import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../provider/account_provider.dart';
import '../../provider/comment_provider.dart';
import '../../provider/notification_provider.dart';
import '../../provider/place_provider.dart';
import '../../provider/post_provider.dart';
import '../../provider/profile_provider.dart';
import '../../services/image_upload_service.dart';
import '../../services/write_errors.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/editable_avatar.dart';
import 'avatar_picker_sheet.dart';
import 'profile_form_rules.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, this.pickAvatar = false});

  /// Mở ngay bảng chọn ảnh đại diện (bấm ảnh ở trang Cá nhân).
  final bool pickAvatar;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  String? _avatarUrl;
  bool _saving = false;
  bool _uploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileProvider>();
    _name.text = profile.name;
    _username.text = profile.username;
    _email.text = profile.email;
    _phone.text = profile.phone;
    _avatarUrl = profile.avatarUrl;
    _name.addListener(_refresh);
    _username.addListener(_refresh);
    if (widget.pickAvatar) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _changeAvatar();
      });
    }
  }

  void _refresh() => setState(() {});

  @override
  void dispose() {
    for (final c in [_name, _username, _email, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  void _showMessage(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _save() async {
    if (_saving || _uploadingAvatar) return;
    if (!_formKey.currentState!.validate()) return;
    final userId = context.read<ProfileProvider>().userId;
    if (userId == null) return;
    final newName = _name.text.trim();

    setState(() => _saving = true);
    final bool saved;
    try {
      saved = await context.read<AccountProvider>().updateInfo(
        userId,
        name: newName,
        email: _email.text,
        phone: _phone.text,
        avatarUrl: _avatarUrl ?? '',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage(WriteErrors.message(e));
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) {
      _showMessage(
        'Không lưu được: email đã được tài khoản khác sử dụng '
        'hoặc không thể đổi email.',
      );
      return;
    }

    // Tên hiển thị được chép sẵn vào bình luận, bài viết, đánh giá đã có,
    // nên đổi tên phải cập nhật luôn các bản chép đó.
    context.read<CommentProvider>().updateGlobalAuthorName(newName);
    context.read<PostProvider>().renameAuthor(userId, newName);
    context.read<PlaceProvider>().renameReviewAuthor(userId, newName);
    context.read<NotificationProvider>().bindUser(userId, name: newName);
    context.read<ProfileProvider>().update(
      name: newName,
      username: _username.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      avatarUrl: _avatarUrl,
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Đã lưu hồ sơ.')));
  }

  Future<void> _changeAvatar() async {
    if (_uploadingAvatar) return;
    final choice = await showAvatarPickerSheet(
      context,
      hasAvatar: _avatarUrl != null,
    );
    if (!mounted) return;
    switch (choice) {
      case null:
        return;
      case RemoveAvatar():
        setState(() => _avatarUrl = null);
      case PickAvatar(:final source):
        await _uploadAvatar(source);
    }
  }

  Future<void> _uploadAvatar(ImageSource source) async {
    final images = context.read<ImageService>();
    try {
      final picked = await images.pick(source);
      if (picked == null || !mounted) return;
      setState(() => _uploadingAvatar = true);
      final url = await images.uploader.upload(
        picked.bytes,
        fileName: picked.name,
        folder: 'avatars',
      );
      if (mounted) setState(() => _avatarUrl = url);
    } on ImageUploadException catch (e) {
      if (mounted) _showMessage(e.message);
    } catch (_) {
      if (mounted) _showMessage('Không mở được ảnh, vui lòng thử lại.');
    } finally {
      if (mounted && _uploadingAvatar) {
        setState(() => _uploadingAvatar = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final canChangeEmail = context.read<AccountProvider>().canChangeEmail;
    final name = _name.text.trim();
    final username = _username.text.trim().replaceAll('@', '');
    final busy = _saving || _uploadingAvatar;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sửa hồ sơ'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpace.sm),
            child: AppButton(
              label: 'Lưu',
              variant: AppButtonVariant.text,
              onPressed: busy ? null : _save,
              loading: _saving,
              small: true,
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.sm,
            AppSpace.lg,
            AppSpace.xl,
          ),
          children: [
            Center(
              child: EditableAvatar(
                name: name.isEmpty ? '?' : name,
                imageUrl: _avatarUrl,
                onTap: _changeAvatar,
                loading: _uploadingAvatar,
                size: 96,
              ),
            ),
            const Gap(AppSpace.md),
            Text(
              name.isEmpty ? 'Tên người dùng' : name,
              textAlign: TextAlign.center,
              style: text.titleMedium,
            ),
            Text(
              username.isEmpty ? '@username' : '@$username',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
            const Gap(AppSpace.xl),
            Text(
              'Thông tin cá nhân',
              style: text.labelLarge!.copyWith(color: palette.textSecondary),
            ),
            const Gap(AppSpace.md),
            AppTextField(
              label: 'Họ và tên',
              controller: _name,
              icon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: ProfileFormRules.name,
            ),
            const Gap(AppSpace.lg),
            AppTextField(
              label: 'Tên tài khoản',
              controller: _username,
              icon: Icons.alternate_email_rounded,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_.]')),
                LengthLimitingTextInputFormatter(20),
              ],
              validator: ProfileFormRules.username,
            ),
            const Gap(AppSpace.lg),
            AppTextField(
              label: 'Email',
              controller: _email,
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              // Firebase cần xác minh qua email mới đổi được địa chỉ email.
              readOnly: !canChangeEmail,
              helperText: canChangeEmail
                  ? null
                  : 'Email đăng nhập không thể đổi trong ứng dụng',
              validator: canChangeEmail ? ProfileFormRules.email : null,
            ),
            const Gap(AppSpace.lg),
            AppTextField(
              label: 'Số điện thoại',
              controller: _phone,
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                PhoneNumberFormatter(),
              ],
              validator: ProfileFormRules.phone,
              onSubmitted: (_) => _save(),
            ),
          ],
        ),
      ),
    );
  }
}
