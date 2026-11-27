import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/post_provider.dart';
import '../../provider/profile_provider.dart';
import '../../services/session_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/user_avatar.dart';

/// Màn đăng bài cộng đồng, mở từ ô "Chia sẻ chuyến đi…". Bài chỉ có chữ.
class CreateCommunityPostPage extends StatefulWidget {
  const CreateCommunityPostPage({super.key});

  @override
  State<CreateCommunityPostPage> createState() =>
      _CreateCommunityPostPageState();
}

class _CreateCommunityPostPageState extends State<CreateCommunityPostPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();
  String _category = 'Kinh nghiệm';
  static const _categories = ['Kinh nghiệm', 'Ẩm thực', 'Địa điểm', 'Hỏi đáp'];

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final profile = context.read<ProfileProvider>();
    context.read<PostProvider>().addCommunityPost(
      author: profile.name,
      authorId: profile.userId,
      title: _title.text.trim(),
      content: _content.text.trim(),
      category: _category,
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng bài cộng đồng')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpace.lg),
          children: [
            Row(
              children: [
                UserAvatar(name: profile.name, imageUrl: profile.avatarUrl),
                const Gap(AppSpace.md),
                Expanded(
                  child: Text(profile.name, style: context.text.titleSmall),
                ),
              ],
            ),
            const Gap(AppSpace.xl),
            TextFormField(
              controller: _title,
              maxLength: 150,
              decoration: const InputDecoration(labelText: 'Tiêu đề'),
              validator: (value) => (value ?? '').trim().length < 5
                  ? 'Tiêu đề cần ít nhất 5 ký tự.'
                  : null,
            ),
            const Gap(AppSpace.md),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Danh mục'),
              items: [
                for (final category in _categories)
                  DropdownMenuItem(value: category, child: Text(category)),
              ],
              onChanged: (value) =>
                  setState(() => _category = value ?? _category),
            ),
            const Gap(AppSpace.lg),
            TextFormField(
              controller: _content,
              minLines: 6,
              maxLines: 12,
              maxLength: 10000,
              decoration: const InputDecoration(
                labelText: 'Nội dung',
                hintText: 'Chia sẻ kinh nghiệm hoặc đặt câu hỏi…',
                alignLabelWithHint: true,
              ),
              validator: (value) => (value ?? '').trim().length < 10
                  ? 'Nội dung cần ít nhất 10 ký tự.'
                  : null,
            ),
            const Gap(AppSpace.lg),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.send_outlined),
              label: const Text('Đăng bài'),
            ),
            if (!SessionService.usesFirebase(context)) ...[
              const Gap(AppSpace.sm),
              Text(
                'Bài đăng được lưu tạm trong bộ nhớ của ứng dụng.',
                textAlign: TextAlign.center,
                style: context.text.labelSmall!.copyWith(
                  color: context.palette.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
