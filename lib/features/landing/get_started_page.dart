import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/layout.dart';
import '../../core/widgets/waveform.dart';

class GetStartedPage extends StatelessWidget {
  const GetStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l10n;

    final voices = app.providers.fold<int>(0, (sum, p) => sum + p.voices.length);

    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 820;
              final copy = _HeroCopy(wide: wide);
              const preview = _ConsolePreview();
              if (!wide) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [copy, const SizedBox(height: 32), preview],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 5, child: copy),
                  const SizedBox(width: 44),
                  const Expanded(flex: 4, child: preview),
                ],
              );
            },
          ),
          const SizedBox(height: 44),
          _Stats(
            providers: app.providers.length,
            voices: voices,
            formats: 2,
          ),
          const SizedBox(height: 52),
          Text(l.t('home.howTitle'), style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),
          const _Steps(),
          const SizedBox(height: 52),
          _FeatureGrid(),
          const SizedBox(height: 52),
          const _CtaBand(),
        ],
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l10n;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('Myanmar TTS Studio'),
        const SizedBox(height: 14),
        Text(
          l.t('home.title'),
          style: text.displaySmall?.copyWith(fontSize: wide ? 44 : 32, height: 1.1),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            l.t('home.subtitle'),
            style: text.bodyMedium?.copyWith(fontSize: 15.5, color: context.muted, height: 1.65),
          ),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: () => context.go('/generator'),
              icon: const Icon(Icons.graphic_eq_rounded, size: 18),
              label: Text(l.t('home.cta')),
            ),
            OutlinedButton.icon(
              onPressed: () => context.go('/download'),
              icon: const Icon(Icons.download_outlined, size: 18),
              label: Text(l.t('home.cta2')),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            const Icon(Icons.lock_outline_rounded, size: 14, color: T.teal),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                l.t('settings.keysHint'),
                style: text.bodySmall?.copyWith(fontSize: 12),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ConsolePreview extends StatelessWidget {
  const _ConsolePreview();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = AppScope.of(context).l10n;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: context.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: context.isDark ? 0.35 : 0.06),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 9, height: 9, decoration: const BoxDecoration(color: Color(0xFFEF6B6B), shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Container(width: 9, height: 9, decoration: const BoxDecoration(color: Color(0xFFF0C05A), shape: BoxShape.circle)),
              const SizedBox(width: 6),
              Container(width: 9, height: 9, decoration: const BoxDecoration(color: Color(0xFF57C97E), shape: BoxShape.circle)),
              const Spacer(),
              StatusPill(label: 'WAV · 24 kHz', color: scheme.primary),
            ],
          ),
          const SizedBox(height: 18),
          Text('presence-studio.mm', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(l.t('app.tagline'), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 16),
          Waveform(playing: true, bars: 38, height: 64),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.sunken,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: const [
                _LogRow(time: '0.0s', event: 'generate', detail: 'gemini · Kore'),
                SizedBox(height: 8),
                _LogRow(time: '1.4s', event: 'audio', detail: '238 KB · wav'),
                SizedBox(height: 8),
                _LogRow(time: '1.5s', event: 'history', detail: 'saved locally'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(Icons.shield_outlined, size: 14, color: context.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Keys stay on device',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({required this.time, required this.event, required this.detail});

  final String time;
  final String event;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final mono = Theme.of(context).textTheme.bodySmall?.copyWith(
      fontFamily: 'monospace',
      fontSize: 11.5,
      height: 1.3,
    );
    return Row(
      children: [
        SizedBox(width: 42, child: Text(time, style: mono?.copyWith(color: context.muted))),
        SizedBox(
          width: 78,
          child: Text(event, style: mono?.copyWith(fontWeight: FontWeight.w700)),
        ),
        Expanded(
          child: Text(detail, style: mono?.copyWith(color: context.muted), overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.providers, required this.voices, required this.formats});

  final int providers;
  final int voices;
  final int formats;

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l10n;
    final items = [
      ('$providers', l.t('home.statProviders')),
      ('$voices', l.t('home.statVoices')),
      ('$formats', l.t('home.statFormats')),
    ];
    return Container(
      decoration: BoxDecoration(
        color: context.sunken,
        borderRadius: BorderRadius.circular(T.radius),
        border: Border.all(color: context.border),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Container(width: 1, height: 36, color: context.border),
            Expanded(
              child: Column(
                children: [
                  Text(
                    items[i].$1,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 26),
                  ),
                  const SizedBox(height: 2),
                  Text(items[i].$2, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l10n;
    final steps = [
      (l.t('home.step1t'), l.t('home.step1b')),
      (l.t('home.step2t'), l.t('home.step2b')),
      (l.t('home.step3t'), l.t('home.step3b')),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 760;
        final children = [
          for (var i = 0; i < steps.length; i++)
            _StepCard(index: i + 1, title: steps[i].$1, body: steps[i].$2),
        ];
        if (!wide) {
          return Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                children[i],
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const SizedBox(width: 14),
                Expanded(child: children[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.index, required this.title, required this.body});

  final int index;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(T.radius),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: scheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$index',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: scheme.primary),
            ),
          ),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(body, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.55)),
        ],
      ),
    );
  }
}

class _FeatureGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l10n;
    final items = [
      (Icons.hub_outlined, l.t('home.f1t'), l.t('home.f1b')),
      (Icons.translate_rounded, l.t('home.f2t'), l.t('home.f2b')),
      (Icons.bolt_rounded, l.t('home.f3t'), l.t('home.f3b')),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 760;
        final cards = [
          for (final item in items)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(T.radius),
                border: Border.all(color: context.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(item.$1, size: 22, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 12),
                  Text(item.$2, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(item.$3, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.55)),
                ],
              ),
            ),
        ];
        if (!wide) {
          return Column(
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                cards[i],
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(width: 14),
                Expanded(child: cards[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CtaBand extends StatelessWidget {
  const _CtaBand();

  @override
  Widget build(BuildContext context) {
    final l = AppScope.of(context).l10n;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, Color.lerp(scheme.primary, T.teal, 0.7)!],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.t('home.title'),
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  l.t('home.subtitle'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 13, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          FilledButton(
            onPressed: () => context.go('/generator'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: scheme.primary,
            ),
            child: Text(l.t('c.getStarted')),
          ),
        ],
      ),
    );
  }
}
