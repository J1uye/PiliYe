import 'dart:math' as math;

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
}

/// HyperOS / MIUI 风格页面转场（Folme 弹簧侧滑 + 景深后退微缩 + 动态暗角）
class MiuixPageTransitionsBuilder extends PageTransitionsBuilder {
  const MiuixPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final isUserGesture = route.popGestureInProgress;

    final primaryCurve = isUserGesture
        ? animation
        : CurvedAnimation(
            parent: animation,
            curve: FolmeCurves.standard,
            reverseCurve: FolmeCurves.standard.flipped,
          );

    final secondaryCurve = isUserGesture
        ? secondaryAnimation
        : CurvedAnimation(
            parent: secondaryAnimation,
            curve: FolmeCurves.standard,
            reverseCurve: FolmeCurves.standard.flipped,
          );

    // 新页面从右侧滑入 + 轻微放大就位
    final slideIn = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(primaryCurve);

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

    return SlideTransition(
      position: slideOut,
      child: ScaleTransition(
        scale: scaleOut,
        child: SlideTransition(
          position: slideIn,
          child: AnimatedBuilder(
            animation: dimOut,
            builder: (context, innerChild) {
              if (dimOut.value <= 0.001) return innerChild!;
              return Stack(
                fit: StackFit.passthrough,
                children: [
                  innerChild!,
                  IgnorePointer(
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: dimOut.value),
                    ),
                  ),
                ],
              );
            },
            child: DecoratedBox(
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
