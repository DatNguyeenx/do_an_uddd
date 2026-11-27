import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/user_avatar.dart';

/// Ô "Chia sẻ chuyến đi…" ở đầu Cộng đồng, thay cho nút nổi "Đăng bài".
/// Chỉ là nút mở màn đăng bài, không nhập chữ trực tiếp.
class CommunityComposer extends StatelessWidget {
  const CommunityComposer({
    super.key,
    required this.onTap,
    this.name,
    this.avatarUrl,
  });

  final VoidCallback onTap;

  /// Tên người đang đăng nhập; `null` với khách.
  final String? name;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: 'Đăng bài cộng đồng',
      excludeSemantics: true,
      child: Card(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.md),
            child: Row(
              children: [
                if (name == null)
                  CircleAvatar(
                    backgroundColor: palette.primaryContainer,
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: palette.onPrimaryContainer,
                    ),
                  )
                else
                  UserAvatar(name: name!, imageUrl: avatarUrl),
                const Gap(AppSpace.md),
                Expanded(
                  child: Text(
                    'Chia sẻ chuyến đi của bạn…',
                    style: context.text.bodyLarge!.copyWith(
                      color: palette.textMuted,
                    ),
                  ),
                ),
                Icon(Icons.edit_outlined, color: palette.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
