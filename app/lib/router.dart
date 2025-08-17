import 'package:app/notifiers/auth_notifier.dart';
import 'package:app/pages/debug/debug_page.dart';
// import 'package:app/pages/gacha/gacha_page.dart';
import 'package:app/pages/home/home_page.dart';
import 'package:app/pages/login/login_page.dart';
import 'package:app/pages/ranking/ranking_page.dart';
import 'package:app/pages/recruit/recruit_page.dart';
import 'package:app/pages/sample/sample_page.dart';
import 'package:app/components/shell_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum Routes {
  home(path: '/', name: 'home'),
  ranking(path: '/ranking', name: 'ranking'),
  // gacha(path: '/gacha', name: 'gacha'),
  recruit(path: '/recruit', name: 'recruit'),
  debug(path: '/debug', name: 'debug'),
  login(path: '/login', name: 'login'),
  sample(path: '/sample/:id', name: 'sample');

  const Routes({required this.path, required this.name});

  final String path;
  final String name;
}

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: Routes.home.path,
    redirect: (context, state) {
      final authState = ref.watch(authNotifierProvider);
      final isLoggedIn = authState.isLoggedIn;
      final isLoggingIn = state.matchedLocation == Routes.login.path;

      if (!isLoggedIn && !isLoggingIn) return Routes.login.path;
      if (isLoggedIn && isLoggingIn) return Routes.home.path;
      return null;
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home.path,
                name: Routes.home.name,
                builder: (_, __) => const HomePage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.ranking.path,
                name: Routes.ranking.name,
                builder: (_, __) => const RankingPage(),
              ),
            ],
          ),
          // StatefulShellBranch(
          //   routes: [
          //     GoRoute(
          //       path: Routes.gacha.path,
          //       name: Routes.gacha.name,
          //       builder: (_, __) => const GachaPage(),
          //     ),
          //   ],
          // ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.recruit.path,
                name: Routes.recruit.name,
                builder: (_, __) => const RecruitPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.debug.path,
        name: Routes.debug.name,
        builder: (_, __) => const DebugPage(),
      ),
      GoRoute(
        path: Routes.login.path,
        name: Routes.login.name,
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: Routes.sample.path,
        name: Routes.sample.name,
        builder: (_, s) => SamplePage(id: s.pathParameters['id']!),
      ),
    ],
  );
});
