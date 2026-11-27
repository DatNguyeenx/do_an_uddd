import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Một dòng trong nhóm menu (Cá nhân, Admin): ô icon, tiêu đề, phụ đề,
/// số đếm hoặc mũi tên bên phải.
class MenuTile extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.count,
    this.onTap,
    this.danger = false,
    this.selected = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final int? count;
  final VoidCallback? onTap;

  /// Dòng nguy hiểm như Đăng xuất: chữ và icon màu danger, không mũi tên.
  final bool danger;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final accent = danger ? palette.danger : palette.primary;
    final note = subtitle;
    return ListTile(
      onTap: onTap,
      selected: selected,
      selectedTileColor: palette.primaryContainer,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: danger ? palette.dangerContainer : palette.surfaceMuted,
          borderRadius: AppRadius.mdAll,
        ),
        child: Icon(icon, size: 20, color: accent),
      ),
      title: Text(
        title,
        style: text.bodyLarge!.copyWith(
          fontWeight: FontWeight.w500,
          color: danger ? palette.danger : palette.textPrimary,
        ),
      ),
      subtitle: note == null ? null : Text(note, style: text.bodySmall),
      trailing: danger
          ? null
          : count != null
          ? Text(
              '$count',
              style: text.labelLarge!.copyWith(color: palette.textSecondary),
            )
          : Icon(Icons.chevron_right_rounded, color: palette.textMuted),
    );
  }
}

/// Khung bo góc chứa nhiều [MenuTile], có đường kẻ giữa các dòng.
class MenuGroup extends StatelessWidget {
  const MenuGroup({super.key, required this.children, this.title});

  final List<Widget> children;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final heading = title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (heading != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xs,
              0,
              AppSpace.xs,
              AppSpace.sm,
            ),
            child: Text(
              heading,
              style: context.text.labelLarge!.copyWith(
                color: context.palette.textSecondary,
              ),
            ),
          ),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}
