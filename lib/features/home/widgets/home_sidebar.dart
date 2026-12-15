import 'package:material_ui/material_ui.dart';
import 'package:rocquet/core/constants/app_constants.dart';
import 'package:rocquet/core/constants/app_destinations.dart';
import 'package:rocquet/core/context_extension.dart';
import 'package:rocquet/core/theme/app_color_scheme.dart';
import 'package:rocquet/core/theme/app_text_theme.dart';
import 'package:rocquet/shared/widgets/app_logo.dart';

/// Navigation shown beside page content on wide layouts.
class HomeSidebar extends StatelessWidget {
  const new({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.onAbout,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback onAbout;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: context.textScaleLerp(from: 240, to: 280),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border(
          right: BorderSide(color: colors.outlineVariant),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 32,
                ),
                child: Column(
                  spacing: 32,
                  children: [
                    const _Header(),
                    _Body(
                      selectedIndex: selectedIndex,
                      onDestinationSelected: onDestinationSelected,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                titleTextStyle: context.textTheme.labelLarge,
                textColor: colors.onSurfaceVariant,
                iconColor: colors.onSurfaceVariant,
                leading: const Icon(Icons.info_outline_rounded),
                title: const Text('About'),
                onTap: onAbout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      children: [
        AppLogo(size: context.textScaleLerp(from: 80, to: 96)),
        Text(
          AppConstants.appTitle,
          style: context.textTheme.appTitle.copyWith(
            color: context.colors.appTitle,
          ),
        ),
        Text(
          AppConstants.appSubtitle,
          style: context.textTheme.appSubtitle.copyWith(
            color: context.colors.appSubtitle,
          ),
        ),
      ],
    );
  }
}

class _Body extends StatelessWidget {
  const new({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      children: [
        for (final d in AppDestinations.values)
          ListTile(
            selected: selectedIndex == d.index,
            selectedTileColor: colors.secondaryContainer,
            selectedColor: colors.onSecondaryContainer,
            textColor: colors.onSurfaceVariant,
            iconColor: colors.onSurfaceVariant,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            leading: Icon(
              selectedIndex == d.index ? d.selectedIcon : d.icon,
            ),
            title: Text(
              d.label,
              style: context.textTheme.labelLarge?.copyWith(
                color: selectedIndex == d.index
                    ? colors.onSecondaryContainer
                    : colors.onSurfaceVariant,
              ),
            ),
            onTap: () => onDestinationSelected(d.index),
          ),
      ],
    );
  }
}
