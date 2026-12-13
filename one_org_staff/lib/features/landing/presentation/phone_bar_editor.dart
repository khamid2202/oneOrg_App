import 'package:flutter/material.dart';

import '../../../app/theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../application/phone_bar_store.dart';
import '../domain/app_items.dart';
import 'teacher_home.dart';

/// Profile → Preferences → Bottom bar: pick and order the phone bar's middle
/// tabs (Home and Profile stay at the ends). A demo of the bar on top, the
/// chosen tabs to reorder or remove, then every other tab to add.
class PhoneBarEditor extends StatelessWidget {
  const PhoneBarEditor({
    super.key,
    required this.tabs,
    required this.defaults,
    required this.candidates,
    required this.onSave,
  });

  final List<AppItem> tabs;
  final List<AppItem> defaults;
  final List<AppItem> candidates;

  /// A new list, or null to go back to the defaults.
  final ValueChanged<List<AppItem>?> onSave;

  bool get _isDefault =>
      tabs.length == defaults.length &&
      Iterable<int>.generate(tabs.length).every((i) => tabs[i] == defaults[i]);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final others = [
      for (final item in candidates)
        if (!tabs.contains(item)) item,
    ];
    final full = tabs.length >= maxPhoneBarTabs;

    Widget demoItem(IconData icon, String label, Color color) => Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: color),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: colors.mutedText),
          ),
        ],
      ),
    );

    return Column(
      key: const ValueKey('phone-bar-editor'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The bar as it will look.
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.line),
          ),
          child: Row(
            children: [
              demoItem(Icons.home_rounded, l.home, colors.accent.solid),
              for (final item in tabs)
                demoItem(
                  appIcon(item),
                  appLabel(l, item, short: true),
                  appHue(context, item).strong,
                ),
              demoItem(Icons.person_rounded, l.profile, colors.mutedText),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorder: (from, to) {
            final next = [...tabs];
            final item = next.removeAt(from);
            next.insert(to > from ? to - 1 : to, item);
            onSave(next);
          },
          children: [
            for (var i = 0; i < tabs.length; i++)
              ListTile(
                key: ValueKey('bar-${tabs[i].name}'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: ReorderableDragStartListener(
                  index: i,
                  child: const Icon(Icons.drag_indicator_rounded),
                ),
                title: Row(
                  children: [
                    Icon(
                      appIcon(tabs[i]),
                      size: 18,
                      color: appHue(context, tabs[i]).strong,
                    ),
                    const SizedBox(width: 8),
                    Flexible(child: Text(appLabel(l, tabs[i]))),
                  ],
                ),
                trailing: IconButton(
                  tooltip: l.phoneBarRemove,
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  onPressed: () => onSave([...tabs]..removeAt(i)),
                ),
              ),
          ],
        ),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            full ? l.phoneBarFull(maxPhoneBarTabs) : l.phoneBarAddHint,
            style: TextStyle(fontSize: 12, color: colors.mutedText),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final item in others)
                ActionChip(
                  key: ValueKey('bar-add-${item.name}'),
                  avatar: Icon(
                    appIcon(item),
                    size: 16,
                    color: appHue(context, item).strong,
                  ),
                  label: Text(appLabel(l, item, short: true)),
                  onPressed: full ? null : () => onSave([...tabs, item]),
                ),
            ],
          ),
        ],
        if (!_isDefault)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              key: const ValueKey('phone-bar-reset'),
              onPressed: () => onSave(null),
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: Text(l.phoneBarReset),
            ),
          ),
      ],
    );
  }
}
