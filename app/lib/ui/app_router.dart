import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../data/models/movie.dart';
import 'home/home_screen.dart';
import 'library/edit_library_entry_screen.dart';
import 'library/library_screen.dart';
import 'movie_details/movie_details_screen.dart';
import 'search/search_screen.dart';
import 'settings/settings_screen.dart';
import 'widgets/app_logo.dart';
import 'widgets/message_view.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      GoRoute(path: '/', redirect: (_, _) => '/home'),
      GoRoute(path: '/search', redirect: (_, _) => '/home/search'),
      // Each tab keeps its own back stack and scroll position.
      StatefulShellRoute(
        builder: (_, _, navigationShell) =>
            _AppShell(navigationShell: navigationShell),
        navigatorContainerBuilder: (_, navigationShell, children) =>
            _TabStack(index: navigationShell.currentIndex, children: children),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (_, _) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'search',
                    name: 'movieSearch',
                    builder: (_, _) => const SearchScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/library',
                builder: (_, _) => const LibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      // Details opens above the tabs and hides the navigation bar.
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/movies/:id',
        name: 'movieDetails',
        builder: (context, state) {
          final movieId = int.tryParse(state.pathParameters['id'] ?? '');
          if (movieId == null || movieId <= 0) {
            return _UnknownRoute(message: context.l10n.invalidMovieId);
          }

          final summary = state.extra;
          return MovieDetailsScreen(
            movieId: movieId,
            summary: summary is Movie && summary.id == movieId ? summary : null,
          );
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/movies/:id/edit',
        name: 'editLibraryEntry',
        builder: (context, state) {
          final movieId = int.tryParse(state.pathParameters['id'] ?? '');
          if (movieId == null || movieId <= 0) {
            return _UnknownRoute(message: context.l10n.invalidMovieId);
          }
          final summary = state.extra;
          return EditLibraryEntryScreen(
            key: ValueKey(movieId),
            movieId: movieId,
            summary: summary is Movie && summary.id == movieId ? summary : null,
          );
        },
      ),
    ],
    errorBuilder: (context, _) =>
        _UnknownRoute(message: context.l10n.pageNotFound),
  );
  ref.onDispose(router.dispose);
  return router;
});

class _AppShell extends StatelessWidget {
  const _AppShell({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        // On wide screens the tabs stay together in the middle.
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              // Tapping the current tab again returns it to its first page.
              onDestinationSelected: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: context.l10n.navHome,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.video_library_outlined),
                  selectedIcon: const Icon(Icons.video_library),
                  label: context.l10n.navLibrary,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: context.l10n.settingsTitle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps every tab alive, like `StatefulShellRoute.indexedStack`, but
/// disables Heroes in hidden tabs. Otherwise a poster shown in both Home
/// and Library would give details two Heroes with the same tag.
class _TabStack extends StatelessWidget {
  const _TabStack({required this.index, required this.children});

  final int index;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: index,
      children: [
        for (final (i, child) in children.indexed)
          HeroMode(
            enabled: i == index,
            child: TickerMode(enabled: i == index, child: child),
          ),
      ],
    );
  }
}

class _UnknownRoute extends StatelessWidget {
  const _UnknownRoute({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const AppLogo()),
      body: MessageView(
        icon: Icons.explore_outlined,
        title: message,
        action: FilledButton(
          onPressed: () => context.go('/home'),
          child: Text(context.l10n.goHome),
        ),
      ),
    );
  }
}
