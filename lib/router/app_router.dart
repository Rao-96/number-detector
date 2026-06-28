import 'package:go_router/go_router.dart';
import 'package:number_detectors/domain/models/detected_number.dart';
import 'package:number_detectors/presentation/screens/app_shell.dart';
import 'package:number_detectors/presentation/screens/browser_mode_screen.dart';
import 'package:number_detectors/presentation/screens/calculation_detail_screen.dart';
import 'package:number_detectors/presentation/screens/capture_mode_screen.dart';
import 'package:number_detectors/presentation/screens/history_detail_screen.dart';
import 'package:number_detectors/presentation/screens/history_screen.dart';
import 'package:number_detectors/presentation/screens/live_mode_screen.dart';
import 'package:number_detectors/presentation/screens/settings_screen.dart';
import 'package:number_detectors/presentation/screens/splash_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/live',
          builder: (context, state) => const LiveModeScreen(),
        ),
        GoRoute(
          path: '/capture',
          builder: (context, state) => const CaptureModeScreen(),
        ),
        GoRoute(
          path: '/browser',
          builder: (context, state) => const BrowserModeScreen(),
        ),
        GoRoute(
          path: '/history',
          builder: (context, state) => const HistoryScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/detail',
      builder: (context, state) {
        final detection = state.extra as DetectedNumber;
        return CalculationDetailScreen(detection: detection);
      },
    ),
    GoRoute(
      path: '/history/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return HistoryDetailScreen(recordId: id);
      },
    ),
  ],
);
