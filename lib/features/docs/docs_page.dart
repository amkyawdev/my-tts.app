import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/layout.dart';

class DocsPage extends StatefulWidget {
  const DocsPage({super.key});

  @override
  State<DocsPage> createState() => _DocsPageState();
}

class _DocsPageState extends State<DocsPage> {
  final _search = TextEditingController();
  String _query = '';

  static const _sections = [
    ('docs.quickstart', 'docs.quickstartBody'),
    ('docs.providers', 'docs.providersBody'),
    ('docs.srt', 'docs.srtBody'),
    ('docs.cors', 'docs.corsBody'),
    ('docs.proxy', 'docs.proxyBody'),
    ('docs.limits', 'docs.limitsBody'),
    ('docs.keys', 'docs.keysBody'),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l10n;
    final query = _query.trim().toLowerCase();
    final visible = _sections.where((s) {
      if (query.isEmpty) return true;
      return l.t(s.$1).toLowerCase().contains(query) || l.t(s.$2).toLowerCase().contains(query);
    }).toList();

    return PageBody(
      maxWidth: 900,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('Docs'),
          const SizedBox(height: 10),
          Text(l.t('docs.title'), style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(l.t('docs.subtitle'), style: TextStyle(color: context.muted)),
          const SizedBox(height: 20),
          TextField(
            controller: _search,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: l.t('docs.search'),
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () {
                        _search.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 20),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(
                child: Text(l.p('docs.noResults', {'q': _query}), style: TextStyle(color: context.muted)),
              ),
            )
          else
            for (final section in visible)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SectionCard(
                  title: l.t(section.$1),
                  child: Text(
                    l.t(section.$2),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.7),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
