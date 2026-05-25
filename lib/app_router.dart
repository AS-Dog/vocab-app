import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'shared/widgets/app_bottom_nav_shell.dart';
import 'features/words/screens/word_list_screen.dart';
import 'features/words/screens/word_form_screen.dart';
import 'features/study/screens/study_home_screen.dart';
import 'features/study/screens/flashcard_screen.dart';
import 'features/study/screens/session_complete_screen.dart';
import 'features/test/screens/test_home_screen.dart';
import 'features/test/screens/spelling_test_screen.dart';
import 'features/test/screens/test_result_screen.dart';
import 'features/stats/screens/stats_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/study',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppBottomNavShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/words',
                builder: (_, __) => const WordListScreen(),
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (_, __) => const WordFormScreen(),
                    parentNavigatorKey: _rootNavigatorKey,
                  ),
                  GoRoute(
                    path: ':id/edit',
                    builder: (context, state) {
                      final id = int.parse(state.pathParameters['id']!);
                      return WordFormScreen(editWordId: id);
                    },
                    parentNavigatorKey: _rootNavigatorKey,
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/study',
                builder: (_, __) => const StudyHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'session',
                    builder: (_, __) => const FlashcardScreen(),
                    parentNavigatorKey: _rootNavigatorKey,
                  ),
                  GoRoute(
                    path: 'complete',
                    builder: (_, __) => const SessionCompleteScreen(),
                    parentNavigatorKey: _rootNavigatorKey,
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/test',
                builder: (_, __) => const TestHomeScreen(),
                routes: [
                  GoRoute(
                    path: 'session',
                    builder: (_, __) => const SpellingTestScreen(),
                    parentNavigatorKey: _rootNavigatorKey,
                  ),
                  GoRoute(
                    path: 'result',
                    builder: (_, __) => const TestResultScreen(),
                    parentNavigatorKey: _rootNavigatorKey,
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/stats',
                builder: (_, __) => const StatsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
