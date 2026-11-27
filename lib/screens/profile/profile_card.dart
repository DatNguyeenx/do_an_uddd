import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/editable_avatar.dart';

/// Thẻ hồ sơ: ảnh, tên, email, vai trò và nút "Sửa hồ sơ".
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    super.key,
    required this.name,
    required this.email,
    required this.avatarUrl,
    required this.onEdit,
    required this.onChangeAvatar,
  });

  final String name;
  final String email;
  final String? avatarUrl;
  final VoidCallback onEdit;
  final VoidCallback onChangeAvatar;

  /// Chèn chỗ ngắt vô hình trước "@" và "." để email dài xuống dòng ở đó,
  /// không bị cắt giữa chữ khi chữ to.
  static String breakableEmail(String email) =>
      email.replaceAllMapped(RegExp(r'[@.]'), (m) => '​${m[0]}');

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                EditableAvatar(
                  name: name,
                  imageUrl: avatarUrl,
                  onTap: onChangeAvatar,
                ),
                const Gap(AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: text.titleMedium),
                      Text(
                        breakableEmail(email),
                        semanticsLabel: email,
                        style: text.bodySmall,
                      ),
                      const Gap(AppSpace.xs),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: palette.primaryContainer,
                          borderRadius: AppRadius.smAll,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpace.sm,
                            vertical: AppSpace.xs / 2,
                          ),
                          child: Text(
                            'Thành viên',
                            style: text.labelSmall!.copyWith(
                              fontWeight: FontWeight.w600,
                              color: palette.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Gap(AppSpace.md),
            AppButton.tonal(
              label: 'Sửa hồ sơ',
              icon: Icons.edit_rounded,
              onPressed: onEdit,
              small: true,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }
}
