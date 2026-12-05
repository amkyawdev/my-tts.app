import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/text.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/waveform.dart';
import '../../../data/models/tts_models.dart';
import '../../../l10n/strings.dart';
import '../../../state/generator_controller.dart';

class PlayerPanel extends StatelessWidget {
  const PlayerPanel({super.key});

  String _statusLabel(GenStatus status, L10n l) => switch (status) {
    GenStatus.idle => l.t('gen.idle'),
    GenStatus.connecting => l.t('gen.connecting'),
    GenStatus.generating => l.t('gen.generating'),
    GenStatus.ready => l.t('gen.ready'),
    GenStatus.error => l.t('gen.error'),
  };

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final gen = GenScope.of(context);
    final l = app.l10n;
    final result = gen.result;
    final color = switch (gen.status) {
      GenStatus.idle => context.muted,
      GenStatus.connecting || GenStatus.generating => T.amber,
      GenStatus.ready => T.teal,
      GenStatus.error => T.danger,
    };

    return Column(
      children: [
        SectionCard(
          title: l.t('gen.result'),
          trailing: StatusPill(label: _statusLabel(gen.status, l), color: color),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Waveform(playing: gen.isPlaying, busy: gen.isBusy, height: 64),
              const SizedBox(height: 10),
              Row(
                children: [
                  IconButton.filled(
                    tooltip: gen.isPlaying ? l.t('gen.pause') : l.t('gen.play'),
                    onPressed: result == null ? null : gen.togglePlay,
                    icon: Icon(gen.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      result == null
                          ? l.t('gen.empty')
                          : [
                              result.format.ext.toUpperCase(),
                              formatBytes(result.byteLength),
                              if (gen.lastDuration != null)
                                '${(gen.lastDuration!.inMilliseconds / 1000).toStringAsFixed(1)}s',
                            ].join(' · '),
                      style: TextStyle(fontSize: 12.5, color: context.muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: result?.format == AudioFormat.wav ? () => _download(context, gen) : null,
                      icon: const Icon(Icons.download_rounded, size: 16),
                      label: Text(l.t('gen.downloadWav')),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: result?.format == AudioFormat.mp3 ? () => _download(context, gen) : null,
                      icon: const Icon(Icons.download_rounded, size: 16),
                      label: Text(l.t('gen.downloadMp3')),
                    ),
                  ),
                  if (result != null &&
                      result.format != AudioFormat.wav &&
                      result.format != AudioFormat.mp3) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _download(context, gen),
                        icon: const Icon(Icons.download_rounded, size: 16),
                        label: Text(result.format.ext.toUpperCase()),
                      ),
                    ),
                  ],
                ],
              ),
              if (gen.notice != null) ...[
                const SizedBox(height: 10),
                Text(
                  gen.notice!,
                  style: const TextStyle(fontSize: 11.5, color: T.amber, height: 1.4),
                ),
              ],
              if (gen.error != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: T.danger.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: T.danger.withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    gen.error!,
                    style: const TextStyle(fontSize: 12, color: T.danger, height: 1.5),
                  ),
                ),
              ],
              if (!gen.hasKey) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => context.go('/settings'),
                    icon: const Icon(Icons.key_rounded, size: 16),
                    label: Text(l.t('gen.noKeyCta')),
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Text(
                l.t('gen.tip'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _download(BuildContext context, GeneratorController gen) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final path = await gen.download();
      if (path != null && path.isNotEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(path)));
      }
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Download failed')));
    }
  }
}
