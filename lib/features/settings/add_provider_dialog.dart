import 'package:flutter/material.dart';

import '../../data/models/tts_models.dart';
import '../../l10n/strings.dart';

class AddProviderDialog extends StatefulWidget {
  const AddProviderDialog({super.key, required this.l10n});

  final L10n l10n;

  @override
  State<AddProviderDialog> createState() => _AddProviderDialogState();
}

class _AddProviderDialogState extends State<AddProviderDialog> {
  final _name = TextEditingController();
  final _baseUrl = TextEditingController(text: 'https://');
  final _model = TextEditingController(text: 'tts-1');
  final _voices = TextEditingController(text: 'alloy, nova');
  ProviderKind _kind = ProviderKind.openAiCompatible;

  @override
  void dispose() {
    _name.dispose();
    _baseUrl.dispose();
    _model.dispose();
    _voices.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l10n;
    return AlertDialog(
      title: Text(l.t('settings.customProvider')),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _name,
                decoration: InputDecoration(labelText: l.t('settings.name')),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<ProviderKind>(
                initialValue: _kind,
                decoration: InputDecoration(labelText: l.t('settings.kind')),
                items: const [
                  DropdownMenuItem(value: ProviderKind.openAiCompatible, child: Text('OpenAI-compatible')),
                  DropdownMenuItem(value: ProviderKind.elevenLabs, child: Text('ElevenLabs')),
                  DropdownMenuItem(value: ProviderKind.googleCloud, child: Text('Google Cloud TTS')),
                  DropdownMenuItem(value: ProviderKind.gemini, child: Text('Gemini / AI Studio')),
                  DropdownMenuItem(value: ProviderKind.burme, child: Text('Burme backend')),
                ],
                onChanged: (value) => setState(() => _kind = value ?? _kind),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _baseUrl,
                decoration: InputDecoration(labelText: l.t('settings.baseUrl')),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _model,
                decoration: InputDecoration(labelText: l.t('settings.model')),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _voices,
                decoration: InputDecoration(labelText: l.t('settings.voices')),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.t('c.cancel'))),
        FilledButton(
          onPressed: () {
            final name = _name.text.trim();
            if (name.isEmpty) return;
            final voices = _voices.text
                .split(',')
                .map((v) => v.trim())
                .where((v) => v.isNotEmpty)
                .map((id) => TtsVoice(id: id, label: id))
                .toList();
            Navigator.pop(
              context,
              TtsProviderSpec(
                id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
                name: name,
                kind: _kind,
                voices: voices,
                models: [_model.text.trim()],
                defaultModel: _model.text.trim(),
                baseUrl: _baseUrl.text.trim(),
                nativeFormat: AudioFormat.mp3,
                supportsSpeed: true,
                builtIn: false,
                voicesAreRemote: _kind == ProviderKind.elevenLabs,
              ),
            );
          },
          child: Text(l.t('c.add')),
        ),
      ],
    );
  }
}
