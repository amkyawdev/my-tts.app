import 'package:flutter/material.dart';

import '../../../app.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/text.dart';
import '../../../core/widgets/layout.dart';
import '../../../state/generator_controller.dart';

class ScriptEditor extends StatefulWidget {
  const ScriptEditor({super.key});

  @override
  State<ScriptEditor> createState() => _ScriptEditorState();
}

class _ScriptEditorState extends State<ScriptEditor> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final gen = GenScope.of(context);
    if (!_focus.hasFocus && _controller.text != gen.text) {
      _controller.value = TextEditingValue(
        text: gen.text,
        selection: TextSelection.collapsed(offset: gen.text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final gen = GenScope.of(context);
    final l = app.l10n;
    final over = gen.wordCount > GeneratorController.wordLimit;
    final hasMyanmar = RegExp(r'[\u1000-\u109F]').hasMatch(gen.text);
    final ratio = (gen.wordCount / GeneratorController.wordLimit).clamp(0.0, 1.0);

    return SectionCard(
      title: l.t('gen.text'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton.icon(
            onPressed: gen.pickFile,
            icon: const Icon(Icons.upload_file_outlined, size: 16),
            label: Text(l.t('gen.upload')),
          ),
          TextButton.icon(
            onPressed: gen.text.isEmpty ? null : gen.clearText,
            icon: const Icon(Icons.clear_all_rounded, size: 16),
            label: Text(l.t('gen.clearText')),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            focusNode: _focus,
            onChanged: gen.setText,
            minLines: 9,
            maxLines: 16,
            style: const TextStyle(fontSize: 15, height: 1.7),
            decoration: InputDecoration(
              hintText: l.t('gen.textHint'),
              hintStyle: TextStyle(fontSize: 13.5, color: context.muted.withValues(alpha: 0.8)),
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 3,
              backgroundColor: context.border,
              color: over ? T.danger : Theme.of(context).colorScheme.primary,
            ),
          ),
          if (gen.text.trim().isNotEmpty && !hasMyanmar) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.info_outline_rounded, size: 13, color: T.amber),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    l.t('gen.notBurmese'),
                    style: const TextStyle(fontSize: 11.5, color: T.amber),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Text(
                '${gen.wordCount} ${l.t('gen.words')}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: over ? T.danger : context.muted,
                ),
              ),
              const SizedBox(width: 12),
              Text('${gen.charCount} ${l.t('gen.chars')}', style: TextStyle(fontSize: 12, color: context.muted)),
              const Spacer(),
              if (over)
                Text(l.t('err.tooLong'), style: const TextStyle(fontSize: 12, color: T.danger))
              else
                Text('~${(gen.charCount / 4).ceil()} tokens', style: TextStyle(fontSize: 12, color: context.muted)),
            ],
          ),
        ],
      ),
    );
  }
}

class SpeedControl extends StatelessWidget {
  const SpeedControl({super.key});

  @override
  Widget build(BuildContext context) {
    final gen = GenScope.of(context);
    final l = AppScope.of(context).l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            FieldLabel(l.t('gen.speed')),
            const Spacer(),
            Text(
              '${gen.speed.toStringAsFixed(2)}×',
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        Slider(
          value: gen.speed.clamp(0.5, 2.0),
          min: 0.5,
          max: 2.0,
          divisions: 30,
          onChanged: gen.setSpeed,
        ),
        Text(l.t('gen.speedHint'), style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 11.5)),
      ],
    );
  }
}

String formatRelativeShort(DateTime when) => formatRelative(when);
