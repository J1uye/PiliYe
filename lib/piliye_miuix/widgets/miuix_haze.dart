import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Miuix Haze 磨砂玻璃表面（参考 chrisbanes/haze 的通透多层质感）
/// 浅色模式呈纯净冰晶感，深色模式呈深邃黑曜石感，避免普通半透明发灰发脏。
class MiuixHazeSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry? padding;
  final Color? tintColor;
  final List<BoxShadow>? boxShadow;
  final bool showBorder;

  const MiuixHazeSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(28)),
    this.blurSigma = 24.0,
    this.padding,
    this.tintColor,
    this.boxShadow,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = tintColor ?? Theme.of(context).colorScheme.primary;
    final safeSigma = blurSigma.isFinite && blurSigma > 0 ? blurSigma : 0.0;

    final topTint = isDark
        ? Color.alphaBlend(
            accent.withValues(alpha: 0.06),
            const Color(0xBF222226),
          )
        : Color.alphaBlend(
            accent.withValues(alpha: 0.04),
            const Color(0xC7FFFFFF),
          );
    final bottomTint = isDark
        ? Color.alphaBlend(
            accent.withValues(alpha: 0.03),
            const Color(0xCC121214),
          )
        : Color.alphaBlend(
            accent.withValues(alpha: 0.02),
            const Color(0xB3F8FAFC),
          );

    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.06);

    final effectiveShadow =
        boxShadow ??
        [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.09),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
          if (!isDark)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
        ];

    final content = padding != null
        ? Padding(padding: padding!, child: child)
        : child;

    final surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topTint, bottomTint],
        ),
        border: showBorder
            ? Border.all(color: borderColor, width: 0.8)
            : null,
      ),
      child: showBorder
          ? Stack(
              fit: StackFit.passthrough,
              children: [
                content,
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 1,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withValues(alpha: 0.0),
                            Colors.white.withValues(
                              alpha: isDark ? 0.24 : 0.88,
                            ),
                            Colors.white.withValues(
                              alpha: isDark ? 0.24 : 0.88,
                            ),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                          stops: const [0.0, 0.14, 0.86, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : content,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: effectiveShadow,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: safeSigma > 0
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: safeSigma, sigmaY: safeSigma),
                child: surface,
              )
            : surface,
      ),
    );
  }
}

/// Miuix 渐进式羽化模糊条（消除顶部/底部栏与滚动内容之间的硬切边）
/// 使用分段递减 BackdropFilter 保证在 Skia/Impeller 下均能真实模糊底层滚动内容，
/// 再叠加 ShaderMask 线性羽化渐变层平滑过渡边缘。
class MiuixProgressiveBlurBar extends StatelessWidget {
  final double height;
  final bool fromTop;
  final double blurSigma;
  final Color? tintColor;

  const MiuixProgressiveBlurBar({
    super.key,
    required this.height,
    this.fromTop = true,
    this.blurSigma = 16.0,
    this.tintColor,
  });

  Widget _buildBlurBand(double sigma) {
    if (sigma <= 0.1) {
      return const SizedBox.expand();
    }
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: const SizedBox.expand(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!height.isFinite || height <= 0) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = tintColor ?? Theme.of(context).scaffoldBackgroundColor;
    final safeSigma = blurSigma.isFinite && blurSigma > 0 ? blurSigma : 0.0;
    final begin = fromTop ? Alignment.topCenter : Alignment.bottomCenter;
    final end = fromTop ? Alignment.bottomCenter : Alignment.topCenter;

    final bands = <Widget>[
      Expanded(flex: 40, child: _buildBlurBand(safeSigma)),
      Expanded(flex: 32, child: _buildBlurBand(safeSigma * 0.5)),
      Expanded(flex: 28, child: _buildBlurBand(safeSigma * 0.18)),
    ];

    return IgnorePointer(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (safeSigma > 0)
              Column(
                children: fromTop ? bands : bands.reversed.toList(),
              ),
            ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (bounds) => LinearGradient(
                begin: begin,
                end: end,
                colors: const [
                  Colors.white,
                  Color(0xD9FFFFFF),
                  Color(0x66FFFFFF),
                  Color(0x00FFFFFF),
                ],
                stops: const [0.0, 0.45, 0.78, 1.0],
              ).createShader(bounds),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: begin,
                    end: end,
                    colors: [
                      baseColor.withValues(alpha: isDark ? 0.74 : 0.82),
                      baseColor.withValues(alpha: isDark ? 0.38 : 0.44),
                      baseColor.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.55, 1.0],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
