import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'app_spacing.dart';

export 'app_palette.dart';
export 'app_spacing.dart';

const String appFontFamily = 'BeVietnamPro';

/// Theme dựng từ [AppPalette]: màn hình dùng widget Material mặc định
/// (Card, TextField, Chip, FilledButton…) là đúng giao diện, không cần tự set style.
abstract final class AppTheme {
  static ThemeData light() => _build(AppPalette.light, Brightness.light);

  /// Chưa dùng: chế độ tối để sau, xem `docs/quy-uoc.md` mục 7.
  static ThemeData dark() => _build(AppPalette.dark, Brightness.dark);

  static TextTheme textTheme(Color primary, Color secondary) {
    TextStyle style(double size, double line, FontWeight weight, Color color) =>
        TextStyle(
          fontFamily: appFontFamily,
          fontFamilyFallback: const ['Roboto'],
          fontSize: size,
          height: line / size,
          fontWeight: weight,
          color: color,
          letterSpacing: 0,
        );
    return TextTheme(
      displaySmall: style(26, 32, FontWeight.w700, primary),
      headlineSmall: style(22, 28, FontWeight.w700, primary),
      titleLarge: style(22, 28, FontWeight.w700, primary),
      titleMedium: style(18, 24, FontWeight.w600, primary),
      titleSmall: style(16, 22, FontWeight.w600, primary),
      bodyLarge: style(15, 22, FontWeight.w400, primary),
      // Cỡ mặc định của Text; giữ 14 như Material để màn cũ chưa làm lại không bị xuống dòng.
      bodyMedium: style(14, 20, FontWeight.w400, primary),
      bodySmall: style(13, 18, FontWeight.w400, secondary),
      labelLarge: style(13, 16, FontWeight.w600, primary),
      labelMedium: style(12, 16, FontWeight.w600, primary),
      labelSmall: style(12, 16, FontWeight.w500, secondary),
    );
  }

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.primaryContainer,
      onPrimaryContainer: p.onPrimaryContainer,
      secondary: p.primary,
      onSecondary: p.onPrimary,
      secondaryContainer: p.primaryContainer,
      onSecondaryContainer: p.onPrimaryContainer,
      tertiary: p.star,
      onTertiary: p.textPrimary,
      error: p.danger,
      onError: p.onPrimary,
      errorContainer: p.dangerContainer,
      onErrorContainer: p.danger,
      surface: p.surface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      surfaceContainerLowest: p.surface,
      surfaceContainerLow: p.background,
      surfaceContainer: p.surfaceMuted,
      surfaceContainerHigh: p.surfaceMuted,
      surfaceContainerHighest: p.surfaceMuted,
      outline: p.textMuted,
      outlineVariant: p.border,
      surfaceTint: Colors.transparent,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: p.textPrimary,
      onInverseSurface: p.surface,
      inversePrimary: p.primaryContainer,
    );
    final text = textTheme(p.textPrimary, p.textSecondary);
    final border = BorderSide(color: p.border);
    const mdShape = RoundedRectangleBorder(borderRadius: AppRadius.mdAll);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20);
    const buttonSize = Size(64, AppSize.button);

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: appFontFamily,
      fontFamilyFallback: const ['Roboto'],
      textTheme: text,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      dividerColor: p.border,
      extensions: [p],
      iconTheme: IconThemeData(color: p.textPrimary, size: 24),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleMedium!.copyWith(fontWeight: FontWeight.w700),
        iconTheme: IconThemeData(color: p.textPrimary),
        actionsIconTheme: IconThemeData(color: p.textPrimary),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.primaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelMedium!.copyWith(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? p.textPrimary
                : p.textSecondary,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? p.onPrimaryContainer
                : p.textSecondary,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: border,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surface,
        selectedColor: p.primaryContainer,
        disabledColor: p.surfaceMuted,
        side: WidgetStateBorderSide.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? BorderSide(color: p.primaryContainer)
              : border,
        ),
        shape: mdShape,
        labelStyle: text.labelLarge!.copyWith(fontWeight: FontWeight.w500),
        secondaryLabelStyle: text.labelLarge!.copyWith(
          color: p.onPrimaryContainer,
        ),
        iconTheme: IconThemeData(color: p.textSecondary, size: 18),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
        showCheckmark: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: mdShape,
          textStyle: text.labelLarge!.copyWith(fontSize: 15),
          disabledBackgroundColor: p.surfaceMuted,
          disabledForegroundColor: p.textMuted,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: mdShape,
          elevation: 0,
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          disabledBackgroundColor: p.surfaceMuted,
          disabledForegroundColor: p.textMuted,
          textStyle: text.labelLarge!.copyWith(fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: mdShape,
          foregroundColor: p.textPrimary,
          backgroundColor: p.surface,
          side: border,
          textStyle: text.labelLarge!.copyWith(fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, AppSize.tapTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
          shape: mdShape,
          foregroundColor: p.primary,
          textStyle: text.labelLarge!.copyWith(fontSize: 14),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size.square(AppSize.tapTarget),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: p.surfaceMuted,
          foregroundColor: p.textSecondary,
          selectedBackgroundColor: p.surface,
          selectedForegroundColor: p.textPrimary,
          side: BorderSide(color: p.border),
          shape: mdShape,
          minimumSize: const Size(0, AppSize.buttonSmall),
          textStyle: text.labelLarge!.copyWith(fontSize: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        hintStyle: text.bodyLarge!.copyWith(color: p.textMuted),
        labelStyle: text.bodyLarge!.copyWith(color: p.textSecondary),
        floatingLabelStyle: text.bodySmall!.copyWith(color: p.primary),
        helperStyle: text.labelSmall!.copyWith(color: p.textMuted),
        errorStyle: text.labelSmall!.copyWith(color: p.danger),
        prefixIconColor: p.textMuted,
        suffixIconColor: p.textMuted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: 15,
        ),
        border: inputBorder(p.border),
        enabledBorder: inputBorder(p.border),
        focusedBorder: inputBorder(p.primary, 2),
        errorBorder: inputBorder(p.danger),
        focusedErrorBorder: inputBorder(p.danger, 2),
        disabledBorder: inputBorder(p.border),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.primary,
        textColor: p.textPrimary,
        titleTextStyle: text.bodyLarge!.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: text.bodySmall,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
        minVerticalPadding: AppSpace.md,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.textPrimary,
        contentTextStyle: text.bodyMedium!.copyWith(color: p.surface),
        actionTextColor: p.primaryContainer,
        shape: mdShape,
        elevation: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        modalBackgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.border,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheetTop),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadius.sheet)),
        ),
        titleTextStyle: text.titleMedium,
        contentTextStyle: text.bodyLarge!.copyWith(color: p.textSecondary),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: border,
        ),
        textStyle: text.bodyLarge,
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: p.primary,
        unselectedLabelColor: p.textSecondary,
        indicatorColor: p.primary,
        dividerColor: p.border,
        labelStyle: text.labelLarge!.copyWith(fontSize: 14),
        unselectedLabelStyle: text.labelLarge!.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.primary,
        linearTrackColor: p.surfaceMuted,
        circularTrackColor: Colors.transparent,
      ),
      badgeTheme: BadgeThemeData(backgroundColor: p.danger),
      dividerTheme: DividerThemeData(color: p.border, space: 1, thickness: 1),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? null : p.border,
        ),
      ),
    );
  }
}

extension AppThemeContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}
