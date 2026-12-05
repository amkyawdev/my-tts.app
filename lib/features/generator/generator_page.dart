import 'package:flutter/material.dart';

import '../../app.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/layout.dart';
import '../../data/services/provider_registry.dart';
import '../../state/generator_controller.dart';
import 'widgets/history_panel.dart';
import 'widgets/player_panel.dart';
import 'widgets/script_editor.dart';
import 'widgets/voice_picker.dart';

class GeneratorPage extends StatelessWidget {
  const GeneratorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final gen = GenScope.of(context);
    final l = app.l10n;
    final statusColor = switch (gen.status) {
      GenStatus.idle => context.muted,
      GenStatus.connecting || GenStatus.generating => T.amber,
      GenStatus.ready => T.teal,
      GenStatus.error => T.danger,
    };

    return PageBody(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.t('gen.title'), style: Theme.of(context).textTheme.headlineMedium),
                  Text(l.t('gen.subtitle'), style: TextStyle(fontSize: 13, color: context.muted)),
                ],
              ),
              StatusPill(
                label: gen.isOfflineEngine
                    ? l.t('gen.offline')
                    : gen.hasKey
                    ? l.t('gen.statusKey')
                    : l.t('gen.statusNoKey'),
                color: gen.isOfflineEngine || !gen.hasKey ? T.amber : T.teal,
                icon: gen.isOfflineEngine
                    ? Icons.cloud_off_rounded
                    : gen.hasKey
                    ? Icons.key_rounded
                    : Icons.key_off_rounded,
              ),
              StatusPill(
                label: gen.isBusy ? l.t('gen.statusBusy') : l.t('gen.ready'),
                color: gen.isBusy ? T.amber : statusColor,
              ),
              StatusPill(label: l.t('gen.limit'), color: Theme.of(context).colorScheme.primary),
            ],
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 980;
              final composer = Column(
                children: [
                  const _ProviderCard(),
                  const SizedBox(height: 12),
                  const ScriptEditor(),
                  const SizedBox(height: 12),
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SpeedControl(),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: gen.canGenerate ? gen.generate : null,
                            icon: gen.isBusy
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.auto_awesome_rounded, size: 18),
                            label: Text(
                              gen.isBusy ? l.t('gen.generating') : l.t('gen.generate'),
                            ),
                          ),
                        ),
                        if (!gen.hasKey) ...[
                          const SizedBox(height: 8),
                          Text(
                            l.t('err.noKey'),
                            style: const TextStyle(fontSize: 11.5, color: T.amber),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );
              final panel = const Column(
                children: [
                  PlayerPanel(),
                  SizedBox(height: 12),
                  HistoryPanel(),
                ],
              );
              if (!wide) {
                return Column(
                  children: [
                    composer,
                    const SizedBox(height: 16),
                    panel,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: composer),
                  const SizedBox(width: 16),
                  Expanded(flex: 2, child: panel),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProviderCard extends StatelessWidget {
  const _ProviderCard();

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final gen = GenScope.of(context);
    final l = app.l10n;
    final models = gen.provider.models;

    return SectionCard(
      title: l.t('gen.provider'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (gen.isOfflineEngine)
            StatusPill(label: l.t('gen.offline'), color: T.amber)
          else if (gen.isAuto)
            StatusPill(label: l.t('gen.auto'), color: Theme.of(context).colorScheme.primary),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            key: ValueKey('provider-${gen.providerId}-${gen.provider.id}'),
            initialValue: gen.providerId,
            isExpanded: true,
            decoration: const InputDecoration(prefixIcon: Icon(Icons.hub_outlined, size: 18)),
            items: [
              DropdownMenuItem(
                value: 'auto',
                child: Text(
                  gen.isAuto ? '${l.t('gen.auto')} · ${gen.provider.name}' : l.t('gen.auto'),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              for (final provider in ProviderRegistry.pickable(app.customProviders))
                DropdownMenuItem(value: provider.id, child: Text(provider.name)),
            ],
            onChanged: (id) {
              if (id != null) gen.setProvider(id);
            },
          ),
          if (gen.isAuto) ...[
            const SizedBox(height: 6),
            Text(
              gen.isOfflineEngine ? l.t('gen.offlineHint') : l.t('gen.autoHint'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
            ),
          ] else if (gen.provider.burmeseNote.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.translate_rounded, size: 13, color: context.muted),
                const SizedBox(width: 5),
                Text(
                  gen.provider.burmeseNote,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
                ),
              ],
            ),
          ],
          if (models.isNotEmpty) ...[
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              key: ValueKey('model-${gen.providerId}-${gen.config.model}'),
              initialValue: gen.config.model ?? gen.provider.defaultModel,
              isExpanded: true,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.memory_rounded, size: 18)),
              items: [
                for (final model in models)
                  DropdownMenuItem(value: model, child: Text(model)),
              ],
              onChanged: (model) {
                if (model == null) return;
                app.updateConfig(gen.config.copyWith(model: model));
              },
            ),
          ],
          const SizedBox(height: 16),
          FieldLabel(
            '${l.t('gen.voice')} · ${gen.voice.label}',
            trailing: gen.isAuto
                ? StatusPill(
                    label: l.t('gen.auto'),
                    color: Theme.of(context).colorScheme.primary,
                  )
                : null,
          ),
          VoicePicker(
            l10n: l,
            voices: gen.voices,
            selectedId: gen.voice.id,
            loading: gen.isLoadingVoices,
            onSelected: gen.setVoice,
          ),
        ],
      ),
    );
  }
}
