import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/coach/coach_page.dart';
import '../../presentation/home/home_page.dart';
import '../../presentation/meal/meal_page.dart';
import '../../presentation/progress/progress_page.dart';
import '../../presentation/reflection/reflection_page.dart';
import '../../presentation/running/running_page.dart';
import '../../presentation/settings/settings_page.dart';
import '../../presentation/shell/app_shell.dart';
import '../../presentation/today/today_page.dart';
import '../../presentation/weight/weight_page.dart';

/// Route names, referenced from widgets so paths stay in one place.
class Routes {
  static const home = '/';
  static const today = '/today';
  static const weight = '/weight';
  static const coach = '/coach';
  static const progress = '/progress';
  static const running = '/running';
  static const meal = '/meal';
  static const reflection = '/reflection';
  static const settings = '/settings';
}

final _rootKey = GlobalKey<NavigatorState>();

GoRouter buildRouter() {
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: Routes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.home, builder: (_, __) => const HomePage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.today, builder: (_, __) => const TodayPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.weight, builder: (_, __) => const WeightPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.coach, builder: (_, __) => const CoachPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.progress, builder: (_, __) => const ProgressPage()),
          ]),
        ],
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.running,
        builder: (_, __) => const RunningPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.meal,
        builder: (_, __) => const MealPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.reflection,
        builder: (_, __) => const ReflectionPage(),
      ),
      GoRoute(
        parentNavigatorKey: _rootKey,
        path: Routes.settings,
        builder: (_, __) => const SettingsPage(),
      ),
    ],
  );
}
