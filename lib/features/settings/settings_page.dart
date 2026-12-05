import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../app.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/layout.dart';
import '../../data/models/tts_models.dart';
import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import 'add_provider_dialog.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _editKey(BuildContext context, TtsProviderSpec provider) async {
    final app = AppScope.of(context);
    final l = app.l10n;
    final keyController = TextEditingController();
    final regionController = TextEditingController(
      text: app.configFor(provider.id).baseUrl ?? provider.baseUrl ?? '',
    );
    final isAzure = provider.kind == ProviderKind.azure;

    final value = await showDialog<(String, String)>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(provider.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.t('settings.keysHint'), style: Theme.of(ctx).textTheme.bodySmall),
            const SizedBox(height: 12),
            TextField(
              controller: keyController,
              autofocus: true,
              obscureText: true,
              decoration: InputDecoration(
                hintText: provider.keyHint,
                prefixIcon: const Icon(Icons.key_rounded, size: 18),
              ),
            ),
            if (isAzure) ...[
              const SizedBox(height: 10),
              TextField(
                controller: regionController,
                decoration: const InputDecoration(
                  labelText: 'Region URL',
                  hintText: 'https://southeastasia.tts.speech.microsoft.com',
                  prefixIcon: Icon(Icons.public_rounded, size: 18),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.t('c.cancel'))),
          if (app.hasKey(provider.id))
            TextButton(
              onPressed: () => Navigator.pop(ctx, ('', regionController.text)),
              child: Text(l.t('c.remove'), style: const TextStyle(color: T.danger)),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, (keyController.text, regionController.text)),
            child: Text(l.t('c.save')),
          ),
        ],
      ),
    );
    if (value == null) return;

    await app.saveKey(provider.id, value.$1);
    if (isAzure && value.$2.trim().isNotEmpty) {
      await app.updateConfig(app.configFor(provider.id).copyWith(baseUrl: value.$2.trim()));
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value.$1.trim().isEmpty ? l.t('settings.keyRemoved') : l.t('settings.keySaved')),
      ),
    );
  }

  Future<void> _addProvider(BuildContext context) async {
    final app = AppScope.of(context);
    final spec = await showDialog<TtsProviderSpec>(
      context: context,
      builder: (ctx) => AddProviderDialog(l10n: app.l10n),
    );
    if (spec == null) return;
    await app.addCustomProvider(spec);
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final l = app.l10n;

    return PageBody(
      maxWidth: 900,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow('Settings'),
          const SizedBox(height: 10),
          Text(l.t('settings.title'), style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(l.t('settings.subtitle'), style: TextStyle(color: context.muted)),
          const SizedBox(height: 24),
          SectionCard(
            title: l.t('settings.appearance'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldLabel(l.t('c.theme')),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text(l.t('c.light')),
                        icon: const Icon(Icons.light_mode_outlined, size: 16),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text(l.t('c.dark')),
                        icon: const Icon(Icons.dark_mode_outlined, size: 16),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text(l.t('c.system')),
                        icon: const Icon(Icons.brightness_auto_outlined, size: 16),
                      ),
                    ],
                    selected: {app.themeMode},
                    showSelectedIcon: false,
                    onSelectionChanged: (value) => app.setThemeMode(value.first),
                  ),
                ),
                const SizedBox(height: 18),
                FieldLabel(l.t('settings.language')),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<AppLang>(
                    segments: [
                      for (final lang in AppLang.values)
                        ButtonSegment(value: lang, label: Text(lang.label)),
                    ],
                    selected: {app.lang},
                    showSelectedIcon: false,
                    onSelectionChanged: (value) => app.setLang(value.first),
                  ),
                ),
                const SizedBox(height: 6),
                Text(l.t('settings.languageHint'), style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: app.autoPlay,
                  onChanged: app.setAutoPlay,
                  title: Text(l.t('gen.autoPlay'), style: Theme.of(context).textTheme.bodyMedium),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: l.t('settings.keys'),
            trailing: TextButton.icon(
              onPressed: () => _addProvider(context),
              icon: const Icon(Icons.add_rounded, size: 16),
              label: Text(l.t('settings.addProvider')),
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(l.t('settings.keysHint'), style: Theme.of(context).textTheme.bodySmall),
                ),
                const SizedBox(height: 10),
                for (final provider in app.providers)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(provider.name, style: Theme.of(context).textTheme.bodyMedium),
                              Text(
                                provider.builtIn ? provider.blurb : l.t('settings.customProvider'),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        StatusPill(
                          label: !provider.requiresKey
                              ? l.t('settings.included')
                              : app.hasKey(provider.id)
                              ? l.t('gen.statusKey')
                              : l.t('gen.statusNoKey'),
                          color: !provider.requiresKey || app.hasKey(provider.id) ? T.teal : T.amber,
                        ),
                        if (provider.requiresKey) ...[
                          const SizedBox(width: 6),
                          IconButton(
                            tooltip: l.t('settings.addKey'),
                            onPressed: () => _editKey(context, provider),
                            icon: const Icon(Icons.key_rounded, size: 18),
                          ),
                        ],
                        if (!provider.builtIn)
                          IconButton(
                            tooltip: l.t('c.remove'),
                            onPressed: () => app.removeCustomProvider(provider.id),
                            icon: const Icon(Icons.delete_outline_rounded, size: 18),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: l.t('settings.proxy'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.t('settings.proxyHint'), style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 10),
                _ProxyField(app: app),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: l.t('settings.storage'),
            child: Row(
              children: [
                Expanded(
                  child: Text(l.t('settings.storageHint'), style: Theme.of(context).textTheme.bodySmall),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    await app.clearHistory();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l.t('settings.historyCleared'))),
                    );
                  },
                  icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                  label: Text(l.t('settings.clearHistory')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SectionCard(
            title: l.t('settings.terms'),
            child: Text(
              l.t('settings.termsBody'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.7),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProxyField extends StatefulWidget {
  const _ProxyField({required this.app});

  final AppState app;

  @override
  State<_ProxyField> createState() => _ProxyFieldState();
}

class _ProxyFieldState extends State<_ProxyField> {
  late final TextEditingController _controller = TextEditingController(text: widget.app.proxyUrl);
  bool _testing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _test() async {
    final messenger = ScaffoldMessenger.of(context);
    final base = _controller.text.trim().replaceAll(RegExp(r'/+$'), '');
    setState(() => _testing = true);
    try {
      final resp = await http
          .get(Uri.parse('$base/health'))
          .timeout(const Duration(seconds: 10));
      final body = resp.body.length > 90 ? '${resp.body.substring(0, 90)}…' : resp.body;
      messenger.showSnackBar(SnackBar(content: Text('${resp.statusCode} · $body')));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.app.l10n;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'https://tts.example.workers.dev',
              prefixIcon: Icon(Icons.cloud_outlined, size: 18),
            ),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: _testing ? null : _test,
          child: _testing
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(l.t('settings.test')),
        ),
        const SizedBox(width: 8),
        FilledButton(
          onPressed: () async {
            await widget.app.setProxyUrl(_controller.text);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.t('c.save'))));
          },
          child: Text(l.t('c.save')),
        ),
      ],
    );
  }
}
