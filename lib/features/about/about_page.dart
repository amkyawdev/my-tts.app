import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/app_info.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../core/widgets/layout.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l10n;
    return PageBody(
      maxWidth: 900,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('About'),
          const SizedBox(height: 10),
          Text(l.t('about.title'), style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(T.radius),
              border: Border.all(color: context.border),
            ),
            child: Row(
              children: [
                const BrandMark(size: 52),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.t('app.name'), style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 2),
                      Text(l.t('app.tagline'), style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                StatusPill(label: 'v${AppInfo.version}', color: T.teal),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _AboutBlock(title: l.t('about.app'), body: l.t('about.appBody')),
          const SizedBox(height: 12),
          _AboutBlock(title: l.t('about.project'), body: l.t('about.projectBody')),
          const SizedBox(height: 12),
          _AboutBlock(title: l.t('about.admin'), body: l.t('about.adminBody')),
          const SizedBox(height: 12),
          SectionCard(
            title: l.t('about.stack'),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const [
                _Tag('Flutter'),
                _Tag('Dart 3'),
                _Tag('Kotlin'),
                _Tag('go_router'),
                _Tag('audioplayers'),
                _Tag('flutter_secure_storage'),
                _Tag('Apache-2.0'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutBlock extends StatelessWidget {
  const _AboutBlock({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      child: Text(body, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.65)),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: context.sunken,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: context.border),
      ),
      child: Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12)),
    );
  }
}
