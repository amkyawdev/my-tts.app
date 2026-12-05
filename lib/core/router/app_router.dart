import 'package:go_router/go_router.dart';

import '../../features/about/about_page.dart';
import '../../features/docs/docs_page.dart';
import '../../features/download/download_page.dart';
import '../../features/generator/generator_page.dart';
import '../../features/landing/get_started_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/shell/app_shell.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(location: state.uri.path, child: child),
      routes: [
        GoRoute(path: '/', builder: (context, state) => const GetStartedPage()),
        GoRoute(path: '/download', builder: (context, state) => const DownloadPage()),
        GoRoute(path: '/generator', builder: (context, state) => const GeneratorPage()),
        GoRoute(path: '/docs', builder: (context, state) => const DocsPage()),
        GoRoute(path: '/about', builder: (context, state) => const AboutPage()),
        GoRoute(path: '/profile', builder: (context, state) => const ProfilePage()),
        GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
      ],
    ),
  ],
);
