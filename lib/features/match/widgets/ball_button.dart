import 'package:material_ui/material_ui.dart';
import 'package:rocquet/core/context_extension.dart';

/// A circular ball button used in match dialogs.
class BallButton extends StatelessWidget {
  const new({
    required this.value,
    required this.onTap,
    this.selected = false,
    this.width = 60,
    super.key,
  });

  /// The number shown on the ball.
  final int value;

  /// Called when tapped. Null renders the button disabled.
  final VoidCallback? onTap;

  /// Whether the ball is highlighted.
  final bool selected;

  /// width/height of the button
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: context.textScaleLerp(from: width, to: width * 1.2),
      width: context.textScaleLerp(from: width, to: width * 1.2),
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          shape: const CircleBorder(),
          side: selected ? BorderSide.none : null,
          textStyle: TextStyle(
            fontSize: width * 0.38,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          backgroundColor: selected ? context.colors.primary : null,
          foregroundColor: selected ? context.colors.onPrimary : null,
        ),
        child: Text('$value'),
      ),
    );
  }
}
