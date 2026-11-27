import 'package:flutter/material.dart';

import '../../services/image_upload_service.dart';
import '../../theme/app_theme.dart';

/// Lựa chọn trong sheet đổi ảnh đại diện.
sealed class AvatarChoice {
  const AvatarChoice();
}

class PickAvatar extends AvatarChoice {
  const PickAvatar(this.source);
  final ImageSource source;
}

class RemoveAvatar extends AvatarChoice {
  const RemoveAvatar();
}

/// Sheet chọn ảnh từ thư viện, chụp ảnh hoặc xoá ảnh hiện tại.
/// Trả về `null` khi người dùng đóng sheet.
Future<AvatarChoice?> showAvatarPickerSheet(
  BuildContext context, {
  required bool hasAvatar,
}) => showModalBottomSheet<AvatarChoice>(
  context: context,
  builder: (sheetContext) {
    final palette = sheetContext.palette;
    Widget option(
      IconData icon,
      String label,
      AvatarChoice choice, {
      bool danger = false,
    }) {
      final color = danger ? palette.danger : palette.primary;
      return ListTile(
        leading: CircleAvatar(
          backgroundColor: danger
              ? palette.dangerContainer
              : palette.primaryContainer,
          child: Icon(icon, color: color),
        ),
        title: Text(
          label,
          style: danger ? TextStyle(color: palette.danger) : null,
        ),
        onTap: () => Navigator.pop(sheetContext, choice),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                0,
                AppSpace.lg,
                AppSpace.sm,
              ),
              child: Text(
                'Thay đổi ảnh đại diện',
                style: sheetContext.text.titleMedium,
              ),
            ),
            option(
              Icons.photo_library_rounded,
              'Chọn từ thư viện',
              const PickAvatar(ImageSource.gallery),
            ),
            option(
              Icons.photo_camera_rounded,
              'Chụp ảnh',
              const PickAvatar(ImageSource.camera),
            ),
            if (hasAvatar)
              option(
                Icons.delete_outline_rounded,
                'Xóa ảnh hiện tại',
                const RemoveAvatar(),
                danger: true,
              ),
          ],
        ),
      ),
    );
  },
);
