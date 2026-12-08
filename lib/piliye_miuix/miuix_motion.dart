import 'dart:math' as math;
import 'dart:ui';

import 'package:PiliPlus/piliye_miuix/miuix_config.dart';
import 'package:PiliPlus/utils/image_utils.dart';
import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// 小米 Folme 物理弹簧曲线（基于标准阻尼谐振子方程）
/// - [damping]: 阻尼比（越大越稳重，越小越 Q 弹；HyperOS 标准转场约 0.88~0.95）
/// - [response]: 响应周期（秒，越小越干脆；HyperOS 常用 0.32~0.45）
class FolmeSpringCurve extends Curve {
  final double damping;
  final double response;
  late final SpringSimulation _sim;
  late final double _duration;

  FolmeSpringCurve({
    this.damping = 0.90,
    this.response = 0.38,
  }) {
    final omega = 2 * math.pi / response;
    final stiffness = omega * omega;
    final dampingCoeff = 2 * damping * omega;
    final desc = SpringDescription(
      mass: 1.0,
      stiffness: stiffness,
      damping: dampingCoeff,
    );
    _sim = SpringSimulation(desc, 0.0, 1.0, 0.0);
    _duration = response * 2.2;
  }

  @override
  double transformInternal(double t) {
    if (t <= 0.0) return 0.0;
    if (t >= 1.0) return 1.0;
    final raw = _sim.x(t * _duration);
    final end = _sim.x(_duration);
    // 归一化确保 t=1.0 精确落到 1.0，无跳变
    return end == 0 ? t : raw / end;
  }
}

/// 预设的 HyperOS / MIUI Folme 物理动效曲线
abstract final class FolmeCurves {
  /// 标准澎湃转场曲线：干脆利落、末端柔和减速
  static final Curve standard = FolmeSpringCurve(damping: 0.90, response: 0.38);

  /// Q 弹微交互曲线：适合开关、按钮、底栏图标回弹
  static final Curve bouncy = FolmeSpringCurve(damping: 0.74, response: 0.34);

  /// 沉稳柔和曲线：适合大卡片与弹窗展开
  static final Curve gentle = FolmeSpringCurve(damping: 0.96, response: 0.46);

  /// 舒展一镜到底曲线：适合 SharedView 卡片无缝放大与缩回
  static final Curve sharedExpand = FolmeSpringCurve(
    damping: 0.94,
    response: 0.44,
  );
}

/// SharedView 一镜到底转场源坐标捕获器
/// 在点击视频卡片瞬间记录卡片的全局 Rect、圆角半径与封面信息，
/// 由紧随其后的 PageRoute 转场一次性消费，超过 1200ms 自动失效。
abstract final class MiuixSharedOrigin {
  static const int _maxAgeMs = 1200;

  static Rect? _pendingRect;
  static double _pendingRadius = 18.0;
  static String? _pendingCover;
  static String? _pendingTitle;
  static int _capturedAtMs = 0;

  /// 捕获当前卡片在屏幕中的全局坐标、圆角与封面信息
  static void capture(
    BuildContext context, {
    double radius = 18.0,
    String? cover,
    String? title,
  }) {
    if (!MiuixConfig.enabled.value ||
        !MiuixConfig.useFolmeMotion.value ||
        !MiuixConfig.useSharedView.value) {
      _pendingRect = null;
      _pendingCover = null;
      _pendingTitle = null;
      return;
    }
    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.attached ||
        !renderObject.hasSize) {
      return;
    }
    final size = renderObject.size;
    if (!size.width.isFinite ||
        !size.height.isFinite ||
        size.width <= 0 ||
        size.height <= 0) {
      return;
    }
    final offset = renderObject.localToGlobal(Offset.zero);
    if (!offset.dx.isFinite || !offset.dy.isFinite) {
      return;
    }
    _pendingRect = offset & size;
    _pendingRadius = (!radius.isFinite || radius < 0) ? 0.0 : radius;
    _pendingCover = cover;
    _pendingTitle = title;
    _capturedAtMs = DateTime.now().millisecondsSinceEpoch;
  }

  /// 消费最近一次捕获的卡片坐标与封面信息（最多消费一次，超时 1200ms 返回 null）
  static (Rect, double, String?, String?)? consume() {
    final rect = _pendingRect;
    final cover = _pendingCover;
    final title = _pendingTitle;
    _pendingRect = null;
    _pendingCover = null;
    _pendingTitle = null;
    if (rect == null) return null;
    final ageMs = DateTime.now().millisecondsSinceEpoch - _capturedAtMs;
    if (ageMs < 0 || ageMs > _maxAgeMs) {
      return null;
    }
    return (rect, _pendingRadius, cover, title);
  }
}

/// HyperOS / MIUI 风格页面转场（SharedView 一镜到底 + Folme 弹簧侧滑 + 景深后退微缩 + 动态暗角）
class MiuixPageTransitionsBuilder extends PageTransitionsBuilder {
  const MiuixPageTransitionsBuilder();

  static final Expando<(Rect, double, String?, String?)> _routeOrigins =
      Expando<(Rect, double, String?, String?)>('miuix_shared_origin');
  static final Expando<bool> _routeChecked =
      Expando<bool>('miuix_shared_checked');

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (_routeChecked[route] == null) {
      _routeChecked[route] = true;
      if (MiuixConfig.enabled.value && MiuixConfig.useSharedView.value) {
        final captured = MiuixSharedOrigin.consume();
        if (captured != null) {
          _routeOrigins[route] = captured;
        }
      }
    }

    final origin = _routeOrigins[route];
    final screenSize = MediaQuery.sizeOf(context);
    final hasSharedOrigin =
        origin != null && screenSize.width >= 1.0 && screenSize.height >= 1.0;

    final isUserGesture = route.popGestureInProgress;
    final activePrimaryCurve =
        hasSharedOrigin ? FolmeCurves.sharedExpand : FolmeCurves.standard;

    final primaryCurve = isUserGesture
        ? animation
        : CurvedAnimation(
            parent: animation,
            curve: activePrimaryCurve,
            reverseCurve: activePrimaryCurve.flipped,
          );

    final secondaryCurve = isUserGesture
        ? secondaryAnimation
        : CurvedAnimation(
            parent: secondaryAnimation,
            curve: FolmeCurves.standard,
            reverseCurve: FolmeCurves.standard.flipped,
          );

    // 旧页面被压在下方时：向左轻微视差移动 + 景深微缩 + 柔和暗化
    final slideOut = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.22, 0.0),
    ).animate(secondaryCurve);

    final scaleOut = Tween<double>(
      begin: 1.0,
      end: 0.94,
    ).animate(secondaryCurve);

    final dimOut = Tween<double>(
      begin: 0.0,
      end: 0.14,
    ).animate(secondaryCurve);

    if (hasSharedOrigin) {
      final (sourceRect, sourceRadius, sourceCover, sourceTitle) = origin;
      final hasCover = sourceCover != null && sourceCover.isNotEmpty;
      final fullRect = Offset.zero & screenSize;
      final clampedSourceRect = Rect.fromLTWH(
        sourceRect.left.clamp(-screenSize.width, screenSize.width),
        sourceRect.top.clamp(-screenSize.height, screenSize.height),
        sourceRect.width.clamp(1.0, screenSize.width),
        sourceRect.height.clamp(1.0, screenSize.height),
      );

      final sharedChild = AnimatedBuilder(
        animation: primaryCurve,
        child: child,
        builder: (context, innerChild) {
          final rawT = primaryCurve.value;
          final isCompleted =
              animation.status == AnimationStatus.completed &&
              (rawT - 1.0).abs() < 0.0001;

          final clampedT = isCompleted ? 1.0 : rawT.clamp(0.0, 1.0);
          final lerped = isCompleted
              ? fullRect
              : (Rect.lerp(clampedSourceRect, fullRect, rawT) ?? fullRect);
          final safeWidth = math.max(1.0, lerped.width);
          final safeHeight = math.max(1.0, lerped.height);
          final radius =
              isCompleted ? 0.0 : math.max(0.0, sourceRadius * (1.0 - rawT));
          final scaleX = safeWidth / screenSize.width;
          final scaleY = safeHeight / screenSize.height;
          final scale = isCompleted ? 1.0 : math.max(scaleX, scaleY);
          final backdropAlpha = isCompleted ? 0.0 : 0.24 * clampedT;
          final blurSigma =
              isCompleted ? 0.0 : (18.0 * clampedT).clamp(0.0, 18.0);
          final contentOpacity = isCompleted
              ? 1.0
              : (hasCover
                    ? ((rawT - 0.12) / 0.45).clamp(0.0, 1.0)
                    : (rawT * 4.0).clamp(0.0, 1.0));
          final coverOpacity =
              (!isCompleted && hasCover)
              ? (1.0 - (clampedT / 0.52)).clamp(0.0, 1.0)
              : 0.0;
          final shadowAlpha = isCompleted
              ? 0.0
              : (hasCover
                    ? 0.20 * (1.0 - clampedT)
                    : 0.18 * (1.0 - clampedT) * contentOpacity);

          return Stack(
            fit: StackFit.expand,
            children: [
              if (!isCompleted && blurSigma >= 0.05)
                IgnorePointer(
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: blurSigma,
                        sigmaY: blurSigma,
                      ),
                      child: ColoredBox(
                        color: Colors.black.withValues(alpha: backdropAlpha),
                      ),
                    ),
                  ),
                )
              else if (backdropAlpha > 0.001)
                IgnorePointer(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: backdropAlpha),
                  ),
                )
              else
                const SizedBox.shrink(),
              Positioned(
                left: lerped.left,
                top: lerped.top,
                width: safeWidth,
                height: safeHeight,
                child: DecoratedBox(
                  decoration: isCompleted
                      ? const BoxDecoration()
                      : BoxDecoration(
                          borderRadius: BorderRadius.circular(radius),
                          boxShadow: shadowAlpha > 0.001
                              ? [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: shadowAlpha,
                                    ),
                                    blurRadius: 24.0 * (1.0 - clampedT) + 4.0,
                                    offset: Offset(0, 6.0 * (1.0 - clampedT)),
                                  ),
                                ]
                              : null,
                        ),
                  child: ClipRRect(
                    borderRadius: isCompleted
                        ? BorderRadius.zero
                        : BorderRadius.circular(radius),
                    clipBehavior: isCompleted ? Clip.none : Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Opacity(
                          opacity: contentOpacity,
                          child: OverflowBox(
                            alignment: Alignment.topCenter,
                            minWidth: screenSize.width,
                            maxWidth: screenSize.width,
                            minHeight: screenSize.height,
                            maxHeight: screenSize.height,
                            child: Transform.scale(
                              scale: scale,
                              alignment: Alignment.topCenter,
                              child: innerChild,
                            ),
                          ),
                        ),
                        if (coverOpacity > 0.001)
                          IgnorePointer(
                            child: Opacity(
                              opacity: coverOpacity,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CachedNetworkImage(
                                    imageUrl: ImageUtils.thumbnailUrl(
                                      sourceCover,
                                      1,
                                    ),
                                    fit: BoxFit.cover,
                                    gaplessPlayback: true,
                                    fadeInDuration: Duration.zero,
                                    fadeOutDuration: Duration.zero,
                                    placeholder: (_, _) =>
                                        const SizedBox.shrink(),
                                    errorBuilder: (_, _, _) =>
                                        const SizedBox.shrink(),
                                  ),
                                  if (sourceTitle != null &&
                                      sourceTitle.isNotEmpty)
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black.withValues(
                                                alpha: 0.62,
                                              ),
                                            ],
                                          ),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            10,
                                            18,
                                            10,
                                            8,
                                          ),
                                          child: Text(
                                            sourceTitle,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              decoration: TextDecoration.none,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );

      return SlideTransition(
        position: slideOut,
        child: ScaleTransition(
          scale: scaleOut,
          child: _buildDimOverlay(dimOut, sharedChild),
        ),
      );
    }

    // 新页面从右侧滑入 + 轻微放大就位
    final slideIn = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(primaryCurve);

    return SlideTransition(
      position: slideOut,
      child: ScaleTransition(
        scale: scaleOut,
        child: SlideTransition(
          position: slideIn,
          child: _buildDimOverlay(
            dimOut,
            DecoratedBox(
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(-4, 0),
                  ),
                ],
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  /// 保持固定 Stack 树结构，避免 secondaryAnimation 启动/结束时重挂载下层页面 State 与视频播放器
  Widget _buildDimOverlay(Animation<double> dimOut, Widget child) {
    return AnimatedBuilder(
      animation: dimOut,
      child: child,
      builder: (context, innerChild) {
        final alpha = dimOut.value.clamp(0.0, 1.0);
        return Stack(
          fit: StackFit.passthrough,
          children: [
            innerChild!,
            if (alpha > 0.001)
              IgnorePointer(
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: alpha),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// HyperOS / MIUI 全局列表阻尼弹性滚动（柔和越界回弹，去除生硬拉伸光晕）
class MiuixScrollBehavior extends MaterialScrollBehavior {
  const MiuixScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      decelerationRate: ScrollDecelerationRate.normal,
      parent: AlwaysScrollableScrollPhysics(),
    );
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
