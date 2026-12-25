import 'package:material_ui/material_ui.dart';
import 'package:rocquet/core/context_extension.dart';

/// One side's straight-pool stats: innings, high run, average.
///
/// Only rendered when the match is straight pool and playing/finished.
class StraightPoolStats extends StatelessWidget {
  const new({
    required this.score,
    required this.innings,
    required this.highRun,
    super.key,
  });

  final int score;
  final int innings;
  final int highRun;

  String get _average {
    if (innings == 0) return '0.00';
    return (score / innings).toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        child: Text(
          'INN: $innings   HIGH: $highRun   AVG: $_average',
          style: TextStyle(
            fontSize: 56,
            color: context.colors.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ),
    );
  }
}
