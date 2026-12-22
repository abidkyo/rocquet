import 'package:material_ui/material_ui.dart';
import 'package:rocquet/core/constants/app_constants.dart';
import 'package:rocquet/core/constants/app_destinations.dart';
import 'package:rocquet/core/constants/layout_breakpoints.dart';
import 'package:rocquet/core/context_extension.dart';
import 'package:rocquet/core/theme/app_color_scheme.dart';
import 'package:rocquet/core/theme/app_text_theme.dart';
import 'package:rocquet/domain/models/match.dart';
import 'package:rocquet/features/about/about_page.dart';
import 'package:rocquet/features/history/match_history_page.dart';
import 'package:rocquet/features/home/widgets/home_content.dart';
import 'package:rocquet/features/home/widgets/home_sidebar.dart';
import 'package:rocquet/features/match/match_page.dart';
import 'package:rocquet/features/match_setup/match_setup_page.dart';
import 'package:rocquet/features/settings/settings_page.dart';
import 'package:rocquet/shared/widgets/app_logo.dart';
import 'package:rocquet/shared/widgets/empty_state.dart';

/// Entry screen and app shell.
class HomePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const _HomeShell();
}

class _HomeShell extends StatefulWidget {
  const new();

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  void _openNewMatch(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const MatchSetupPage(),
      ),
    );
  }

  void _openMatch(BuildContext context, Match match) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MatchPage(match: match),
      ),
    );
  }

  void _openAbout(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AboutPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= LayoutBreakpoints.wide;

        return PopScope(
          canPop: _selectedIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) return;
            _selectTab(0);
          },
          child: Scaffold(
            appBar: isWide
                ? null
                : AppBar(
                    automaticallyImplyLeading: false,
                    toolbarHeight: context.textScaleLerp(from: 64, to: 84),
                    actions: [
                      IconButton(
                        onPressed: () => _openAbout(context),
                        icon: const Icon(Icons.info_outline_rounded),
                        tooltip: 'About Rocquet',
                      ),
                    ],
                    actionsPadding: const EdgeInsets.only(right: 8),
                    title: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        AppLogo(size: context.textScaleLerp(from: 40, to: 48)),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                          ),
                        ),
                      ],
                    ),
                  ),
            body: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (isWide)
                    HomeSidebar(
                      selectedIndex: _selectedIndex,
                      onDestinationSelected: _selectTab,
                      onAbout: () => _openAbout(context),
                    ),
                  Expanded(
                    child: switch (AppDestinations.values[_selectedIndex]) {
                      .home => HomeContent(
                        onNewMatch: () => _openNewMatch(context),
                        onOpenMatch: (match) => _openMatch(context, match),
                        onSeeAllMatches: () => _selectTab(
                          AppDestinations.matches.index,
                        ),
                      ),
                      .players => const EmptyState(
                        icon: Icons.people_outline,
                        title: 'Players',
                        message: 'Player management is coming soon.',
                      ),
                      .matches => MatchHistoryPage(
                        onOpenMatch: (match) => _openMatch(context, match),
                      ),
                      .settings => const SettingsPage(),
                    },
                  ),
                ],
              ),
            ),
            bottomNavigationBar: isWide
                ? null
                : NavigationBar(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _selectTab,
                    destinations: [
                      for (final d in AppDestinations.values)
                        NavigationDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.selectedIcon),
                          label: d.label,
                        ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
