import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/auto_avatar.dart';
import '../../core/widgets/brand.dart';

class _NavItem {
  const _NavItem(this.path, this.labelKey, this.icon);

  final String path;
  final String labelKey;
  final IconData icon;
}

const _navItems = [
  _NavItem('/', 'nav.home', Icons.space_dashboard_outlined),
  _NavItem('/generator', 'nav.generator', Icons.graphic_eq_rounded),
  _NavItem('/docs', 'nav.docs', Icons.menu_book_outlined),
  _NavItem('/about', 'nav.about', Icons.info_outline_rounded),
  _NavItem('/download', 'nav.download', Icons.download_outlined),
];

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  bool _isActive(String path) {
    if (path == '/') return location == '/';
    return location == path || location.startsWith('$path/');
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l10n;
    final wide = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      drawer: wide
          ? null
          : Drawer(
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
                      child: BrandLockup(),
                    ),
                    const Divider(),
                    for (final item in _navItems)
                      ListTile(
                        leading: Icon(item.icon, size: 20),
                        title: Text(l.t(item.labelKey)),
                        selected: _isActive(item.path),
                        onTap: () {
                          Navigator.of(context).pop();
                          context.go(item.path);
                        },
                      ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.person_outline_rounded, size: 20),
                      title: Text(l.t('nav.profile')),
                      onTap: () {
                        Navigator.of(context).pop();
                        context.go('/profile');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.settings_outlined, size: 20),
                      title: Text(l.t('nav.settings')),
                      onTap: () {
                        Navigator.of(context).pop();
                        context.go('/settings');
                      },
                    ),
                  ],
                ),
              ),
            ),
      body: Column(
        children: [
          _TopBar(location: location, wide: wide, isActive: _isActive),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.location, required this.wide, required this.isActive});

  final String location;
  final bool wide;
  final bool Function(String path) isActive;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l10n;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        border: Border(bottom: BorderSide(color: context.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: T.maxWidth),
            child: SizedBox(
              height: 62,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    if (!wide)
                      IconButton(
                        tooltip: l.t('nav.menu'),
                        icon: const Icon(Icons.menu_rounded),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => context.go('/'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                        child: BrandLockup(compact: !wide),
                      ),
                    ),
                    if (wide) ...[
                      const SizedBox(width: 22),
                      for (final item in _navItems)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: TextButton(
                            onPressed: () => context.go(item.path),
                            style: TextButton.styleFrom(
                              foregroundColor: isActive(item.path) ? scheme.primary : context.muted,
                              backgroundColor: isActive(item.path)
                                  ? scheme.primary.withValues(alpha: 0.09)
                                  : Colors.transparent,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                            ),
                            child: Text(l.t(item.labelKey)),
                          ),
                        ),
                    ],
                    const Spacer(),
                    IconButton(
                      tooltip: l.t('nav.settings'),
                      onPressed: () => context.go('/settings'),
                      icon: const Icon(Icons.settings_outlined, size: 20),
                    ),
                    const SizedBox(width: 4),
                    Tooltip(
                      message: l.t('nav.profile'),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => context.go('/profile'),
                        child: AutoAvatar(index: app.profile.avatarIndex, size: 32),
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
