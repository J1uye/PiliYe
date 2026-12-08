import 'package:PiliPlus/piliye_miuix/miuix_config.dart';
import 'package:PiliPlus/piliye_miuix/miuix_motion.dart';
import 'package:material_ui/material_ui.dart';

/// Miuix (HyperOS 澎湃设计语言) 主题叠加层
/// 在原库生成的 ThemeData 之上无损叠加 HyperOS 色彩层次、超椭圆圆角与控件规范
abstract final class MiuixThemeOverlay {
  static const Color lightBackground = Color(0xFFF7F7F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF0F0F2);
  static const Color lightDivider = Color(0x0F000000);

  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF1A1A1A);
  static const Color darkSurfaceVariant = Color(0xFF262626);
  static const Color darkDivider = Color(0x14FFFFFF);

  /// 超椭圆（Squircle 近似）平滑圆角形状
  static ShapeBorder squircleShape(double radius) {
    if (!MiuixConfig.useSquircleCards.value) {
      return RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));
    }
    return ContinuousRectangleBorder(
      borderRadius: BorderRadius.circular(radius * 1.45),
    );
  }

  static ThemeData apply(ThemeData base, {required bool isDark}) {
    if (!MiuixConfig.enabled.value) {
      return base;
    }

    final preset = MiuixConfig.currentAccent;
    final primary = isDark ? preset.darkPrimary : preset.lightPrimary;
    final bg = isDark ? darkBackground : lightBackground;
    final surface = isDark ? darkSurface : lightSurface;
    final surfaceVariant = isDark ? darkSurfaceVariant : lightSurfaceVariant;
    final onSurface = isDark ? const Color(0xFFF5F5F5) : const Color(0xFF111111);
    final secondaryText = isDark
        ? const Color(0xFFA1A1AA)
        : const Color(0xFF666666);

    // [PiliYe-Miuix] 使用 Color.alphaBlend 生成实心柔和容器色与高对比度前景色，
    // 避免 CustomToast 等组件调用 .withValues(alpha: 1.0) 时将半透明容器还原为纯 primary 导致文字隐身
    final primaryContainer = Color.alphaBlend(
      primary.withValues(alpha: isDark ? 0.24 : 0.14),
      surface,
    );
    final onPrimaryContainer = Color.alphaBlend(
      (isDark ? Colors.white : Colors.black).withValues(
        alpha: isDark ? 0.45 : 0.18,
      ),
      primary,
    );
    final secondaryContainer = Color.alphaBlend(
      primary.withValues(alpha: isDark ? 0.20 : 0.12),
      surface,
    );
    final onSecondaryContainer = onPrimaryContainer;

    final colorScheme = base.colorScheme.copyWith(
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: primaryContainer,
      onPrimaryContainer: onPrimaryContainer,
      inversePrimary: primary.withValues(alpha: isDark ? 0.85 : 0.75),
      secondary: primary,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      surface: bg,
      onSurface: onSurface,
      onSurfaceVariant: secondaryText,
      surfaceTint: Colors.transparent,
      surfaceContainerLowest: surface,
      surfaceContainerLow: surface,
      surfaceContainer: surface,
      surfaceContainerHigh: surfaceVariant,
      surfaceContainerHighest: surfaceVariant,
      outlineVariant: isDark ? darkDivider : lightDivider,
    );

    return base.copyWith(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      dividerColor: isDark ? darkDivider : lightDivider,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: onSurface,
        titleTextStyle: base.appBarTheme.titleTextStyle?.copyWith(
          color: onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 17,
        ),
      ),
      cardTheme: base.cardTheme.copyWith(
        color: surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: squircleShape(18),
      ),
      dialogTheme: base.dialogTheme.copyWith(
        backgroundColor: isDark ? const Color(0xFF202022) : lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: squircleShape(28),
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        backgroundColor: isDark ? const Color(0xFF202022) : lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: const ContinuousRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
        ),
      ),
      navigationBarTheme: base.navigationBarTheme.copyWith(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primary.withValues(alpha: isDark ? 0.22 : 0.14),
        indicatorShape: const StadiumBorder(),
      ),
      popupMenuTheme: base.popupMenuTheme.copyWith(
        color: isDark ? const Color(0xFF202022) : lightSurface,
        surfaceTintColor: Colors.transparent,
        shape: squircleShape(18),
      ),
      switchTheme: SwitchThemeData(
        padding: EdgeInsets.zero,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return primary;
          }
          return isDark ? const Color(0xFF3A3A3D) : const Color(0xFFE2E4E8);
        }),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: primary,
        inactiveTrackColor: isDark
            ? const Color(0xFF2E2E32)
            : const Color(0xFFE6E8EC),
        thumbColor: Colors.white,
        overlayColor: primary.withValues(alpha: 0.16),
        trackHeight: 8,
      ),
      pageTransitionsTheme: MiuixConfig.useFolmeMotion.value
          ? const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: MiuixPageTransitionsBuilder(),
                TargetPlatform.iOS: MiuixPageTransitionsBuilder(),
                TargetPlatform.windows: MiuixPageTransitionsBuilder(),
                TargetPlatform.macOS: MiuixPageTransitionsBuilder(),
                TargetPlatform.linux: MiuixPageTransitionsBuilder(),
              },
            )
          : base.pageTransitionsTheme,
    );
  }
}
