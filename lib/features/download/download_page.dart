import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../core/app_info.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/layout.dart';

class DownloadPage extends StatelessWidget {
  const DownloadPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l10n;
    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('Get the app'),
          const SizedBox(height: 10),
          Text(l.t('download.title'), style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(l.t('download.subtitle'), style: TextStyle(color: context.muted, height: 1.6)),
          const SizedBox(height: 28),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 720;
              final cards = [
                _PlatformCard(
                  icon: Icons.android_rounded,
                  title: l.t('download.android'),
                  body: l.t('download.androidBody'),
                  action: l.t('download.apk'),
                  meta: 'v${AppInfo.version} · arm64',
                ),
                _PlatformCard(
                  icon: Icons.phone_iphone_rounded,
                  title: l.t('download.ios'),
                  body: l.t('download.iosBody'),
                  action: l.t('download.testflight'),
                  meta: 'v${AppInfo.version} · TestFlight',
                ),
              ];
              if (!wide) {
                return Column(
                  children: [
                    cards[0],
                    const SizedBox(height: 14),
                    cards[1],
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: cards[0]),
                    const SizedBox(width: 14),
                    Expanded(child: cards[1]),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _WebCard(),
          const SizedBox(height: 28),
          SectionCard(
            title: l.t('download.requirements'),
            child: Column(
              children: const [
                _Requirement(label: 'Web', value: 'Chrome, Edge, Safari 16+, Firefox 110+'),
                _Requirement(label: 'Android', value: '8.0 (API 26) and newer · 60 MB'),
                _Requirement(label: 'iOS', value: '15.0 and newer · 55 MB'),
                _Requirement(label: 'Network', value: 'Provider API reachable, or your own proxy'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlatformCard extends StatelessWidget {
  const _PlatformCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
    required this.meta,
  });

  final IconData icon;
  final String title;
  final String body;
  final String action;
  final String meta;

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l10n;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(T.radius),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: scheme.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    Text(meta, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
              StatusPill(label: l.t('c.soon'), color: T.amber),
            ],
          ),
          const SizedBox(height: 14),
          Text(body, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.55)),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: null,
              icon: const Icon(Icons.download_rounded, size: 18),
              label: Text(action),
            ),
          ),
        ],
      ),
    );
  }
}

class _WebCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l10n;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.sunken,
        borderRadius: BorderRadius.circular(T.radius),
        border: Border.all(color: context.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.public_rounded, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Web app', style: Theme.of(context).textTheme.titleMedium),
                Text(l.t('download.subtitle'), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: () => context.go('/generator'),
            child: Text(l.t('download.web')),
          ),
        ],
      ),
    );
  }
}

class _Requirement extends StatelessWidget {
  const _Requirement({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(
            child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
