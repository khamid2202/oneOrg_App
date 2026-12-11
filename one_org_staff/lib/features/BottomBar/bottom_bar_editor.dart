import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/sub_page.dart';
import '../landing/domain/app_items.dart';
import '../landing/presentation/teacher_home.dart'
    show appHue, appIcon, appLabel;
import 'bar_tabs.dart';

/// Profile → Bottom bar: pick and order the tabs between Home and Profile.
/// Drag a row by its handle to move it; the bar changes as you edit.
class BottomBarEditorPage extends StatelessWidget {
  const BottomBarEditorPage({
    super.key,
    required this.tabs,
    required this.defaults,
    required this.candidates,
  });

  final BarTabs tabs;
  final List<AppItem> defaults;

  /// Every app this person can open, in Home order.
  final List<AppItem> candidates;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: tabs,
      builder: (context, _) {
        final current = resolveBarTabs(
          saved: tabs.saved,
          defaults: defaults,
          candidates: candidates,
        );
        final rest = [
          for (final item in candidates)
            if (!current.contains(item)) item,
        ];
        final full = current.length >= maxBarTabs;
        final colors = appColorsOf(context);
        final muted = Theme.of(
          context,
        ).textTheme.bodySmall?.copyWith(color: colors.mutedText);

        return SubPage(
          title: l.barTitle,
          actions: [
            if (tabs.isCustom)
              TextButton(
                onPressed: () => tabs.save(null),
                child: Text(l.barReset),
              ),
          ],
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(l.barHint, style: muted),
              const SizedBox(height: 4),
              Text(l.barCount(current.length, maxBarTabs), style: muted),
              const SizedBox(height: 10),
              _Card(
                children: [
                  _FixedRow(icon: Icons.home_rounded, label: l.home),
                  ReorderableListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    onReorder: (from, to) {
                      final next = [...current];
                      final item = next.removeAt(from);
                      next.insert(to > from ? to - 1 : to, item);
                      tabs.save(next);
                    },
                    children: [
                      for (var i = 0; i < current.length; i++)
                        _AppRow(
                          key: ValueKey(current[i]),
                          item: current[i],
                          handle: ReorderableDragStartListener(
                            index: i,
                            child: Icon(
                              Icons.drag_indicator_rounded,
                              color: colors.mutedText,
                            ),
                          ),
                          action: IconButton(
                            tooltip: l.barRemove,
                            icon: const Icon(Icons.close_rounded, size: 20),
                            onPressed: () => tabs.save([
                              for (final t in current)
                                if (t != current[i]) t,
                            ]),
                          ),
                        ),
                    ],
                  ),
                  _FixedRow(icon: Icons.person_rounded, label: l.profile),
                ],
              ),
              if (rest.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(full ? l.barFull : l.barAdd, style: muted),
                const SizedBox(height: 8),
                _Card(
                  children: [
                    for (final item in rest)
                      _AppRow(
                        key: ValueKey(item),
                        item: item,
                        action: IconButton(
                          tooltip: l.barAddOne,
                          icon: const Icon(Icons.add_rounded, size: 20),
                          onPressed: full
                              ? null
                              : () => tabs.save([...current, item]),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.line),
      ),
      child: Column(children: children),
    );
  }
}

/// Home and Profile: always there, so greyed and without controls.
class _FixedRow extends StatelessWidget {
  const _FixedRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final muted = appColorsOf(context).mutedText;
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          const SizedBox(width: 16),
          Icon(icon, size: 20, color: muted),
          const SizedBox(width: 14),
          Text(label, style: TextStyle(color: muted)),
        ],
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({
    super.key,
    required this.item,
    required this.action,
    this.handle,
  });

  final AppItem item;
  final Widget action;
  final Widget? handle;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Material(
      color: appColorsOf(context).card,
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            const SizedBox(width: 16),
            Icon(appIcon(item), size: 20, color: appHue(context, item).strong),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                appLabel(l, item),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            action,
            if (handle != null) ...[handle!, const SizedBox(width: 12)],
          ],
        ),
      ),
    );
  }
}
