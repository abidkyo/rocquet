import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:rocquet/core/constants/layout_breakpoints.dart';
import 'package:rocquet/features/match/match_timer_notifier.dart';

/// Displays the elapsed time of the current match.
class MatchTimer extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < LayoutBreakpoints.compact;

    final formatted = context.select<MatchTimerNotifier, String>(
      (notifier) => notifier.formatted,
    );

    return FittedBox(
      child: Row(
        spacing: 6,
        children: [
          Icon(
            Icons.schedule_rounded,
            size: isCompact ? 18 : 36,
          ),
          Text(
            formatted,
            style: TextStyle(
              fontSize: isCompact ? 22 : 44,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
