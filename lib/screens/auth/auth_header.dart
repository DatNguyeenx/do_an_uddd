import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Logo Việt Đi, tiêu đề và một câu giới thiệu ở đầu màn Đăng nhập, Đăng ký.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showBrand = true,
  });

  final String title;
  final String subtitle;
  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBrand) ...[
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: palette.primary,
                  borderRadius: AppRadius.smAll,
                ),
                child: Icon(
                  Icons.explore_rounded,
                  size: 20,
                  color: palette.onPrimary,
                ),
              ),
              const Gap(AppSpace.sm),
              Expanded(
                child: Text(
                  'Việt Đi',
                  style: text.titleMedium!.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const Gap(AppSpace.xxl),
        ],
        Text(title, style: text.headlineSmall),
        const Gap(AppSpace.sm),
        Text(
          subtitle,
          style: text.bodyLarge!.copyWith(color: palette.textSecondary),
        ),
      ],
    );
  }
}
