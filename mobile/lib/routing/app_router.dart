import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/dev/component_gallery_page.dart';
import '../features/dev/dev_role_page.dart';
import '../features/shell/role_shell.dart';
import '../shared/widgets/placeholder_page.dart';

class _Tab {
  const _Tab(this.path, this.title);

  final String path;
  final String title;
}

const _tabs = [
  _Tab('home', 'Home'),
  _Tab('bookings', 'Bookings'),
  _Tab('messages', 'Messages'),
  _Tab('profile', 'Profile'),
];

/// One shell with four tabs for a role ('student' or 'tutor').
/// Route names look like 'student-home' and 'tutor-bookings'.
StatefulShellRoute _roleShell(String role) {
  return StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) =>
        RoleShell(navigationShell: navigationShell),
    branches: [
      for (final tab in _tabs)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/$role/${tab.path}',
              name: '$role-${tab.path}',
              builder: (context, state) => PlaceholderPage(title: tab.title),
            ),
          ],
        ),
    ],
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/dev',
    routes: [
      GoRoute(
        path: '/dev',
        name: 'dev',
        builder: (context, state) => const DevRolePage(),
      ),
      if (kDebugMode)
        GoRoute(
          path: '/dev/gallery',
          name: 'dev-gallery',
          builder: (context, state) => const ComponentGalleryPage(),
        ),
      _roleShell('student'),
      _roleShell('tutor'),
    ],
  );
});
