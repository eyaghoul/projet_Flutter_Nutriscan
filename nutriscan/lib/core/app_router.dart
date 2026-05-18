import 'package:go_router/go_router.dart';
import 'package:nutriscan/pages/scanner_page.dart';

import '../pages/login_page.dart';
import '../pages/register_page.dart';
import '../pages/history_page.dart';
import '../pages/main_layout.dart';
import '../pages/health_info_page.dart';
import '../pages/health_tips_page.dart';
import '../pages/scan_history_page.dart';

final router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LoginPage(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const MainLayout(),
    ),
    GoRoute(
      path: '/scan',
      builder: (context, state) => const ScannerPage(),
    ),
    GoRoute(
      path: '/history',
      builder: (context, state) => const HistoryPage(),
    ),
    GoRoute(
      path: '/health-info',
      builder: (context, state) => const HealthInfoPage(),
    ),
    GoRoute(
      path: '/health-tips',
      builder: (context, state) => const HealthTipsPage(),
    ),
    GoRoute(
      path: '/scan-history',
      builder: (context, state) => const ScanHistoryPage(),
    ),
  ],
);