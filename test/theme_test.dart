import 'package:do_an/constants/app_colors.dart';
import 'package:do_an/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('theme sáng dùng đúng màu token và font Be Vietnam Pro', () {
    final theme = AppTheme.light();
    final p = AppPalette.light;
    expect(theme.colorScheme.primary, const Color(0xFF0F766E));
    expect(theme.colorScheme.primaryContainer, const Color(0xFFD3EEE9));
    expect(theme.scaffoldBackgroundColor, const Color(0xFFF5F7F6));
    expect(theme.extension<AppPalette>(), p);
    expect(theme.textTheme.bodyLarge!.fontFamily, appFontFamily);
    expect(theme.textTheme.labelSmall!.fontSize, 12);
    expect(theme.textTheme.displaySmall!.fontSize, 26);
    expect(theme.cardTheme.elevation, 0);
  });

  test('AppColors khớp với AppPalette.light', () {
    final p = AppPalette.light;
    expect(AppColors.primary, p.primary);
    expect(AppColors.background, p.background);
    expect(AppColors.surface, p.surface);
    expect(AppColors.surfaceMuted, p.surfaceMuted);
    expect(AppColors.border, p.border);
    expect(AppColors.textPrimary, p.textPrimary);
    expect(AppColors.textSecondary, p.textSecondary);
    expect(AppColors.textMuted, p.textMuted);
    expect(AppColors.accent, p.primaryContainer);
    expect(AppColors.onAccent, p.onPrimaryContainer);
    expect(AppColors.star, p.star);
    expect(AppColors.success, p.success);
    expect(AppColors.warning, p.warning);
    expect(AppColors.danger, p.danger);
    expect(AppColors.successContainer, p.successContainer);
    expect(AppColors.warningContainer, p.warningContainer);
    expect(AppColors.dangerContainer, p.dangerContainer);
  });

  test('bảng màu tối khai báo sẵn và nội suy được', () {
    final dark = AppTheme.dark();
    expect(dark.brightness, Brightness.dark);
    expect(dark.colorScheme.primary, AppPalette.dark.primary);
    final mid = AppPalette.light.lerp(AppPalette.dark, 0.5);
    expect(mid.primary, Color.lerp(AppPalette.light.primary, AppPalette.dark.primary, 0.5));
  });

  testWidgets('context.palette đọc được từ theme', (tester) async {
    late AppPalette palette;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Builder(builder: (context) {
        palette = context.palette;
        return const SizedBox();
      }),
    ));
    expect(palette.star, const Color(0xFFE59A0B));
  });
}
