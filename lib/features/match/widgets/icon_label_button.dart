import 'package:material_ui/material_ui.dart';
import 'package:rocquet/core/constants/layout_breakpoints.dart';
import 'package:rocquet/core/theme/theme_extension.dart';

/// Icon with an optional label, collapsing to a tooltip on compact widths.
class IconLabelButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.tooltip,
    this.foregroundColor,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < LayoutBreakpoints.compact;

    final tooltip = this.tooltip;

    return SizedBox(
      width: isCompact ? 56 : 68,
      height: isCompact ? 56 : 60,
      child: IconButton(
        onPressed: onPressed,
        style: IconButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          foregroundColor: foregroundColor ?? context.colors.primary,
        ),
        tooltip: tooltip ?? label,
        icon: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 2,
          children: [
            Icon(icon, size: 28),
            if (!isCompact)
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: context.textTheme.labelMedium,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
