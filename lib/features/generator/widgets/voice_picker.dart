import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/models/tts_models.dart';
import '../../../l10n/strings.dart';

class VoicePicker extends StatefulWidget {
  const VoicePicker({
    super.key,
    required this.l10n,
    required this.voices,
    required this.selectedId,
    required this.onSelected,
    this.loading = false,
  });

  final L10n l10n;
  final List<TtsVoice> voices;
  final String selectedId;
  final ValueChanged<String> onSelected;
  final bool loading;

  @override
  State<VoicePicker> createState() => _VoicePickerState();
}

class _VoicePickerState extends State<VoicePicker> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final l = widget.l10n;
    final voices = widget.voices.where((v) {
      if (_filter == 'all') return true;
      return v.gender.toLowerCase() == _filter;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _FilterChip(
                    label: l.t('gen.all'),
                    selected: _filter == 'all',
                    onTap: () => setState(() => _filter = 'all'),
                  ),
                  _FilterChip(
                    label: l.t('profile.female'),
                    selected: _filter == 'female',
                    onTap: () => setState(() => _filter = 'female'),
                  ),
                  _FilterChip(
                    label: l.t('profile.male'),
                    selected: _filter == 'male',
                    onTap: () => setState(() => _filter = 'male'),
                  ),
                ],
              ),
            ),
            if (widget.loading)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (voices.isEmpty)
          Text(l.t('gen.noVoices'), style: Theme.of(context).textTheme.bodySmall)
        else
          Container(
            constraints: const BoxConstraints(maxHeight: 208),
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 6, right: 2),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final voice in voices)
                    ChoiceChip(
                      label: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            voice.gender == 'female'
                                ? Icons.face_3_outlined
                                : voice.gender == 'male'
                                ? Icons.face_6_outlined
                                : Icons.record_voice_over_outlined,
                            size: 14,
                            color: voice.id == widget.selectedId
                                ? Theme.of(context).colorScheme.primary
                                : context.muted,
                          ),
                          const SizedBox(width: 5),
                          Text(voice.label),
                        ],
                      ),
                      selected: voice.id == widget.selectedId,
                      onSelected: (_) => widget.onSelected(voice.id),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? scheme.primary.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? scheme.primary.withValues(alpha: 0.4) : context.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? scheme.primary : context.muted,
          ),
        ),
      ),
    );
  }
}
