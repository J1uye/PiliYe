import 'dart:ui';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    final navBg = isDark
        ? const Color(0xD918181A)
        : const Color(0xDEFFFFFF);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.06);

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, bottomInset > 0 ? bottomInset : 14),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                  decoration: BoxDecoration(
                    color: navBg,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: borderColor, width: 1),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (var i = 0; i < destinations.length; i++)
                        Expanded(
                          child: _MiuixNavItem(
                            destination: destinations[i],
                            selected: i == selectedIndex,
                            primaryColor: cs.primary,
                            mutedColor: cs.onSurfaceVariant,
                            isDark: isDark,
                            onTap: () => onDestinationSelected(i),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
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
  final bool isDark;
  final VoidCallback onTap;

  const _MiuixNavItem({
    required this.destination,
    required this.selected,
    required this.primaryColor,
    required this.mutedColor,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_MiuixNavItem> createState() => _MiuixNavItemState();
}

class _MiuixNavItemState extends State<_MiuixNavItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final activeBg = widget.primaryColor.withValues(
      alpha: widget.isDark ? 0.22 : 0.13,
    );
    final fgColor = widget.selected ? widget.primaryColor : widget.mutedColor;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          decoration: BoxDecoration(
            color: widget.selected ? activeBg : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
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
                  fontWeight:
                      widget.selected ? FontWeight.w700 : FontWeight.w500,
                  color: fgColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
