import 'package:PiliPlus/piliye_miuix/miuix_motion.dart';
import 'package:PiliPlus/piliye_miuix/widgets/miuix_haze.dart';
import 'package:material_ui/material_ui.dart';

class MiuixNavDestination {
  final String label;
  final Widget icon;
  final Widget selectedIcon;

  const MiuixNavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });
}

/// Miuix (HyperOS 风格) 悬浮胶囊底部导航栏
class MiuixFloatingNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<MiuixNavDestination> destinations;

  const MiuixFloatingNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  @override
  Widget build(BuildContext context) {
    if (destinations.isEmpty) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    final safeIndex = selectedIndex.clamp(0, destinations.length - 1).toInt();
    final availableWidth =
        (MediaQuery.sizeOf(context).width - 32).clamp(160.0, 460.0);
    final targetWidth = (availableWidth * (2 / 3)).clamp(180.0, 306.0);
    final minNeeded =
        (destinations.length * 52.0).clamp(160.0, availableWidth);
    final pillWidth = targetWidth < minNeeded ? minNeeded : targetWidth;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        bottomInset > 0 ? bottomInset : 14,
      ),
      child: Center(
        heightFactor: 1,
        child: SizedBox(
          width: pillWidth,
          child: MiuixHazeSurface(
            borderRadius: const BorderRadius.all(Radius.circular(28)),
            blurSigma: 24,
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final itemWidth =
                    constraints.maxWidth.isFinite && constraints.maxWidth > 0
                    ? constraints.maxWidth / destinations.length
                    : 0.0;

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (itemWidth > 0)
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 360),
                        curve: FolmeCurves.bouncy,
                        left: safeIndex * itemWidth,
                        width: itemWidth,
                        top: 0,
                        bottom: 0,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.all(
                                Radius.circular(22),
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  cs.primary.withValues(
                                    alpha: isDark ? 0.28 : 0.16,
                                  ),
                                  cs.primary.withValues(
                                    alpha: isDark ? 0.18 : 0.10,
                                  ),
                                ],
                              ),
                              border: Border.all(
                                color: cs.primary.withValues(
                                  alpha: isDark ? 0.30 : 0.18,
                                ),
                                width: 0.8,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        for (var i = 0; i < destinations.length; i++)
                          Expanded(
                            child: _MiuixNavItem(
                              destination: destinations[i],
                              selected: i == safeIndex,
                              primaryColor: cs.primary,
                              mutedColor: cs.onSurfaceVariant,
                              onTap: () => onDestinationSelected(i),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _MiuixNavItem extends StatefulWidget {
  final MiuixNavDestination destination;
  final bool selected;
  final Color primaryColor;
  final Color mutedColor;
  final VoidCallback onTap;

  const _MiuixNavItem({
    required this.destination,
    required this.selected,
    required this.primaryColor,
    required this.mutedColor,
    required this.onTap,
  });

  @override
  State<_MiuixNavItem> createState() => _MiuixNavItemState();
}

class _MiuixNavItemState extends State<_MiuixNavItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final targetColor = widget.selected
        ? widget.primaryColor
        : widget.mutedColor;

    return Semantics(
      selected: widget.selected,
      button: true,
      label: widget.destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.90 : (widget.selected ? 1.04 : 1.0),
          duration: _pressed
              ? const Duration(milliseconds: 120)
              : const Duration(milliseconds: 300),
          curve: _pressed ? Curves.easeOutCubic : FolmeCurves.bouncy,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: targetColor),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              builder: (context, animatedColor, _) {
                final fgColor = animatedColor ?? targetColor;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconTheme(
                      data: IconThemeData(color: fgColor, size: 22),
                      child: widget.selected
                          ? widget.destination.selectedIcon
                          : widget.destination.icon,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.destination.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: widget.selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: fgColor,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
