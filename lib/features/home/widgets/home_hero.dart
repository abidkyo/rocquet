import 'package:material_ui/material_ui.dart';
import 'package:rocquet/core/context_extension.dart';

/// The home page welcome panel and primary action.
class HomeHero extends StatelessWidget {
  const new({
    required this.onNewMatch,
    super.key,
  });

  /// Called when the user starts a new match.
  final VoidCallback onNewMatch;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Card(
      color: colors.primaryContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: onNewMatch,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ready to play?',
                style: context.textTheme.headlineSmall?.copyWith(
                  color: colors.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Set up a match and keep score.',
                style: context.textTheme.bodyLarge?.copyWith(
                  color: colors.onPrimaryContainer.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onNewMatch,
                icon: Icon(
                  Icons.add_rounded,
                  size: context.textScaleLerp(from: 18, to: 26),
                ),
                label: const Text('New Match'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
