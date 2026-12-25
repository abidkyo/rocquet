import 'package:material_ui/material_ui.dart';
import 'package:rocquet/core/context_extension.dart';
import 'package:rocquet/domain/models/match_side.dart';

/// Displays the players of a side.
class PlayerNameDisplay extends StatelessWidget {
  const new({required this.side, this.isWinner = false, super.key});

  final MatchSide side;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final maxLines = side.players.length > 1 ? 1 : 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fontSize = constraints.maxHeight * 0.4;

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            if (isWinner)
              Icon(
                Icons.emoji_events_rounded,
                color: context.colors.tertiary,
                size: fontSize * 0.8,
              ),
            Flexible(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final player in side.players)
                    Text(
                      player.name,
                      style: TextStyle(
                        fontSize: fontSize,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                        color: context.colors.tertiary,
                      ),
                      maxLines: maxLines,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
