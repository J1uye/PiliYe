import 'dart:ui';

import 'package:PiliPlus/piliye_miuix/miuix_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Miuix 超椭圆卡片（带澎湃 OS 轻柔按压缩放反馈）
class MiuixCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final double radius;

  const MiuixCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.radius = 18,
  });

  @override
  State<MiuixCard> createState() => _MiuixCardState();
}

class _MiuixCardState extends State<MiuixCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark
        ? MiuixThemeOverlay.darkSurface
        : MiuixThemeOverlay.lightSurface;

    Widget content = Material(
      color: bg,
      shape: MiuixThemeOverlay.squircleShape(widget.radius),
      clipBehavior: Clip.antiAlias,
      child: widget.padding != null
          ? Padding(padding: widget.padding!, child: widget.child)
          : widget.child,
    );

    if (widget.onTap == null) return content;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: content,
      ),
    );
  }
}

/// Miuix 经典澎湃 Switch（大圆滑块 + 按压弹性微拉伸）
class MiuixSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const MiuixSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  State<MiuixSwitch> createState() => _MiuixSwitchState();
}

class _MiuixSwitchState extends State<MiuixSwitch> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final trackColor = widget.value
        ? primary
        : (isDark ? const Color(0xFF3A3A3D) : const Color(0xFFE2E4E8));

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onChanged(!widget.value);
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        width: 50,
        height: 28,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: trackColor,
          borderRadius: BorderRadius.circular(999),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          alignment:
              widget.value ? Alignment.centerRight : Alignment.centerLeft,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            width: _pressed ? 27 : 22,
            height: 22,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(999),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2E000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Miuix 粗圆角胶囊 Slider
class MiuixSlider extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;

  const MiuixSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0.0,
    this.max = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = Theme.of(context).colorScheme.primary;
    final trackBg = isDark ? const Color(0xFF2E2E32) : const Color(0xFFE6E8EC);
    final fraction = ((value - min) / (max - min)).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        void update(double localDx) {
          final nextFrac = (localDx / constraints.maxWidth).clamp(0.0, 1.0);
          onChanged(min + nextFrac * (max - min));
        }

        return GestureDetector(
          onHorizontalDragUpdate: (d) => update(d.localPosition.dx),
          onTapDown: (d) => update(d.localPosition.dx),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              height: 28,
              width: double.infinity,
              color: trackBg,
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 60),
                width: (constraints.maxWidth * fraction).clamp(24.0, constraints.maxWidth),
                height: 28,
                decoration: BoxDecoration(
                  color: primary,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Miuix 分组设置卡片容器（对应 miuix-preference）
class MiuixPreferenceGroup extends StatelessWidget {
  final String? title;
  final List<Widget> children;

  const MiuixPreferenceGroup({
    super.key,
    this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final dividerColor = Theme.of(context).dividerColor;
    final secondaryText = Theme.of(context).colorScheme.onSurfaceVariant;

    final List<Widget> separated = [];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        separated.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(height: 1, thickness: 1, color: dividerColor),
          ),
        );
      }
      separated.add(children[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 8),
            child: Text(
              title!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: secondaryText,
              ),
            ),
          ),
        MiuixCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: separated,
          ),
        ),
      ],
    );
  }
}

/// Miuix 设置项单行
class MiuixPreferenceTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const MiuixPreferenceTile({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: cs.onSurface,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 12,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Miuix SuperDialog：HyperOS 底部上滑超椭圆双按钮弹窗
Future<bool?> showMiuixSuperDialog({
  required BuildContext context,
  required String title,
  required String message,
  String cancelText = '取消',
  String confirmText = '确认',
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final cs = Theme.of(context).colorScheme;
  final dialogBg = isDark ? const Color(0xFF202022) : Colors.white;
  final secondaryBtnBg =
      isDark ? const Color(0xFF2E2E32) : const Color(0xFFF0F0F2);

  final baseShape = MiuixThemeOverlay.squircleShape(28);
  final borderSide = BorderSide(
    color: isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.black.withValues(alpha: 0.06),
    width: 0.8,
  );
  final cardShape = baseShape is OutlinedBorder
      ? baseShape.copyWith(side: borderSide)
      : baseShape;

  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: isDark ? 0.52 : 0.30),
    clipBehavior: Clip.none,
    isScrollControlled: true,
    builder: (ctx) {
      final routeAnimation = ModalRoute.of(ctx)?.animation;
      return AnimatedBuilder(
        animation: routeAnimation ?? kAlwaysCompleteAnimation,
        builder: (context, child) {
          final progress = Curves.easeOutCubic.transform(
            (routeAnimation?.value ?? 1.0).clamp(0.0, 1.0),
          );
          final sigma = 12.0 * progress;
          if (sigma < 0.01) {
            return child!;
          }
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: child,
          );
        },
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Material(
              color: dialogBg,
              shape: cardShape,
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: secondaryBtnBg,
                              foregroundColor: cs.onSurface,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: MiuixThemeOverlay.squircleShape(16)
                                  as OutlinedBorder,
                            ),
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: Text(cancelText),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: cs.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: MiuixThemeOverlay.squircleShape(16)
                                  as OutlinedBorder,
                            ),
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: Text(confirmText),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
