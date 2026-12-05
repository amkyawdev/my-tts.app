import 'package:flutter/material.dart';

import '../../../app.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/text.dart';
import '../../../core/widgets/layout.dart';

class HistoryPanel extends StatelessWidget {
  const HistoryPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final gen = GenScope.of(context);
    final l = app.l10n;
    final items = app.history.take(12).toList();

    return SectionCard(
      title: l.t('gen.history'),
      trailing: Text(
        '${app.history.length}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
      child: items.isEmpty
          ? Text(l.t('gen.historyEmpty'), style: Theme.of(context).textTheme.bodySmall)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: null,
                  isExpanded: true,
                  hint: Text(l.t('gen.history')),
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.history_rounded, size: 18)),
                  items: [
                    for (final item in items)
                      DropdownMenuItem(
                        value: item.id,
                        child: Text(
                          '${item.voiceLabel} · ${item.providerName} · ${formatRelative(item.createdAt)}',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12.5),
                        ),
                      ),
                  ],
                  onChanged: (id) {
                    if (id == null) return;
                    gen.restore(items.firstWhere((item) => item.id == id));
                  },
                ),
                const SizedBox(height: 10),
                for (final item in items.take(3))
                  InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () => gen.restore(item),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.graphic_eq_rounded, size: 15),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.preview,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            formatRelative(item.createdAt),
                            style: TextStyle(fontSize: 11, color: context.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
