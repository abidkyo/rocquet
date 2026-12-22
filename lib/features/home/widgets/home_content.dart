import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:rocquet/core/constants/layout_breakpoints.dart';
import 'package:rocquet/core/context_extension.dart';
import 'package:rocquet/domain/models/match.dart';
import 'package:rocquet/features/home/widgets/home_hero.dart';
import 'package:rocquet/features/match/match_list_notifier.dart';
import 'package:rocquet/shared/widgets/empty_state.dart';
import 'package:rocquet/shared/widgets/match_grid.dart';

/// The Home tab content.
class HomeContent extends StatelessWidget {
  const new({
    required this.onNewMatch,
    required this.onOpenMatch,
    required this.onSeeAllMatches,
    super.key,
  });

  /// Maximum number of finished matches shown on the home page.
  static const int _maxRecentMatches = 10;

  final VoidCallback onNewMatch;
  final ValueChanged<Match> onOpenMatch;
  final VoidCallback onSeeAllMatches;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = size.width < LayoutBreakpoints.compact ? 16.0 : 24.0;

    final matches = context.watch<MatchListNotifier>();
    final ongoing = matches.getPlaying();
    final recent = matches.getFinished(limit: _maxRecentMatches);

    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: LayoutBreakpoints.homeContentMax,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 32,
            children: [
              HomeHero(onNewMatch: onNewMatch),
              if (ongoing.isNotEmpty)
                _Section(
                  title: 'Continue Matches',
                  trailing: '${ongoing.length} active',
                  child: MatchGrid(matches: ongoing, onTap: onOpenMatch),
                ),
              _Section(
                title: 'Recent Matches',
                trailing: 'See all',
                onTrailingTap: onSeeAllMatches,
                child: recent.isEmpty
                    ? const EmptyState(
                        title: 'No finished matches yet',
                        message: 'Finish a match and it will show up here.',
                      )
                    : MatchGrid(matches: recent, onTap: onOpenMatch),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const new({
    required this.title,
    required this.child,
    this.trailing,
    this.onTrailingTap,
  });

  final String title;
  final Widget child;
  final String? trailing;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    final onTrailingTap = this.onTrailingTap;

    return Column(
      spacing: 16,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Expanded(
              child: Text(
                title,
                style: context.textTheme.titleLarge!.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (trailing != null)
              TextButton(
                onPressed: onTrailingTap,
                style: TextButton.styleFrom(
                  disabledForegroundColor: context.colors.onSurfaceVariant,
                ),
                child: Text(trailing),
              ),
          ],
        ),
        child,
      ],
    );
  }
}
