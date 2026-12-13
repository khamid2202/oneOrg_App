import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/sub_page.dart';
import '../landing/domain/app_items.dart';
import '../landing/presentation/teacher_home.dart'
    show appHue, appIcon, appLabel;
import 'bar_tabs.dart';
import 'bottom_menu.dart';

/// Profile → Bottom bar: a demo of the phone bar in the middle of the page,
/// with the apps to pick from scrolling above it. Hold an app and drag it into
/// a slot (or tap it), drag tabs to reorder, tap one to take it out. The real
/// bar changes on Done. The web has the same in Settings → Preferences.
class BottomBarEditorPage extends StatefulWidget {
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
  State<BottomBarEditorPage> createState() => _BottomBarEditorPageState();
}

class _BottomBarEditorPageState extends State<BottomBarEditorPage> {
  /// The bar as saved; Reset and Done show only while the draft differs.
  late List<AppItem> _start = resolveBarTabs(
    saved: widget.tabs.saved,
    defaults: widget.defaults,
    candidates: widget.candidates,
  );
  late List<AppItem> _draft = _start;

  /// An app tapped while the bar is full: the next tab tapped gives way to it.
  AppItem? _picked;

  List<AppItem> get _defaults => widget.defaults.take(maxBarTabs).toList();

  void _change(List<AppItem> next) => setState(() {
    _draft = next;
    _picked = null;
  });

  void _remove(AppItem item) => _change([
    for (final tab in _draft)
      if (tab != item) tab,
  ]);

  /// Puts [item] in [slot]: a tab moves there, a new app takes the slot over.
  void _place(AppItem item, int slot) {
    final next = [..._draft];
    if (!next.remove(item) && slot < next.length) next.removeAt(slot);
    next.insert(slot < next.length ? slot : next.length, item);
    _change(next);
  }

  void _tapApp(AppItem item) {
    if (_draft.length < maxBarTabs) return _change([..._draft, item]);
    setState(() => _picked = _picked == item ? null : item);
  }

  void _tapTab(AppItem item, int slot) {
    final picked = _picked;
    picked == null ? _remove(item) : _place(picked, slot);
  }

  /// Back to the default tabs, at once.
  void _reset() {
    unawaited(widget.tabs.save(null));
    _start = _defaults;
    _change(_defaults);
  }

  void _done() {
    unawaited(widget.tabs.save(listEquals(_draft, _defaults) ? null : _draft));
    Navigator.of(context).pop();
  }

  BottomMenuItem _face(AppItem item) => BottomMenuItem(
    label: appLabel(AppLocalizations.of(context), item, short: true),
    icon: appIcon(item),
    color: appHue(context, item).strong,
  );

  /// What follows the finger.
  Widget _lifted(AppItem item) {
    final colors = appColorsOf(context);
    return Material(
      color: colors.card,
      elevation: 6,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 72,
        child: BottomMenuButton(
          item: _face(item),
          isSelected: false,
          onTap: () {},
        ),
      ),
    );
  }

  static Offset _centred(Draggable<Object> _, BuildContext _, Offset _) =>
      const Offset(36, 28);

  Widget _tray() {
    final colors = appColorsOf(context);
    final items = [
      for (final item in widget.candidates)
        if (!_draft.contains(item)) item,
    ];
    return GridView.builder(
      key: const ValueKey('bar-tray'),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 96,
        mainAxisExtent: 68,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final picked = _picked == item;
        final tile = DecoratedBox(
          decoration: BoxDecoration(
            color: picked ? colors.softBg : null,
            borderRadius: BorderRadius.circular(12),
            border: picked ? Border.all(color: colors.ring, width: 2) : null,
          ),
          child: Center(
            child: BottomMenuButton(
              item: _face(item),
              isSelected: false,
              onTap: () => _tapApp(item),
            ),
          ),
        );
        // Held, not pulled: a pull scrolls the tray.
        return LongPressDraggable<AppItem>(
          key: ValueKey('bar-app-${item.name}'),
          data: item,
          delay: const Duration(milliseconds: 180),
          dragAnchorStrategy: _centred,
          feedback: _lifted(item),
          childWhenDragging: Opacity(opacity: 0.3, child: tile),
          child: tile,
        );
      },
    );
  }

  Widget _slot(int slot) {
    final colors = appColorsOf(context);
    final item = slot < _draft.length ? _draft[slot] : null;
    return DragTarget<AppItem>(
      key: ValueKey('bar-slot-$slot'),
      onAcceptWithDetails: (details) => _place(details.data, slot),
      builder: (context, over, _) {
        final Widget child;
        if (item == null) {
          child = SizedBox(
            height: 54,
            child: Center(
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: colors.line, width: 1.5),
                ),
                child: Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: colors.mutedText,
                ),
              ),
            ),
          );
        } else {
          final tab = Stack(
            alignment: Alignment.topCenter,
            children: [
              BottomMenuButton(
                item: _face(item),
                isSelected: false,
                onTap: () => _tapTab(item, slot),
              ),
              if (_picked == null)
                Positioned(
                  top: 0,
                  child: IgnorePointer(
                    child: Transform.translate(
                      offset: const Offset(15, 0),
                      child: const CircleAvatar(
                        radius: 8,
                        backgroundColor: Color(0xFF64748B),
                        child: Icon(
                          Icons.close_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
          child = Draggable<AppItem>(
            data: item,
            dragAnchorStrategy: _centred,
            feedback: _lifted(item),
            // Dropped outside the bar: taken out of it.
            onDraggableCanceled: (_, _) => _remove(item),
            childWhenDragging: Opacity(opacity: 0.3, child: tab),
            child: tab,
          );
        }
        return DecoratedBox(
          decoration: BoxDecoration(
            color: over.isEmpty ? null : colors.softBg,
            borderRadius: BorderRadius.circular(12),
          ),
          child: child,
        );
      },
    );
  }

  Widget _bar() {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    Widget fixed(String label, IconData icon) => Expanded(
      child: IgnorePointer(
        child: BottomMenuButton(
          item: BottomMenuItem(label: label, icon: icon),
          isSelected: false,
          onTap: () {},
        ),
      ),
    );
    return Material(
      color: colors.card,
      shape: Border.symmetric(horizontal: BorderSide(color: colors.line)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            fixed(l.home, Icons.home_rounded),
            for (var slot = 0; slot < maxBarTabs; slot++)
              Expanded(child: _slot(slot)),
            fixed(l.profile, Icons.person_rounded),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    const small = ButtonStyle(
      visualDensity: VisualDensity.compact,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      minimumSize: WidgetStatePropertyAll(Size(0, 32)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
      textStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
    return SubPage(
      title: l.barTitle,
      actions: [
        if (!listEquals(_draft, _start)) ...[
          TextButton(
            key: const ValueKey('bar-reset'),
            style: small,
            onPressed: _reset,
            child: Text(l.reset),
          ),
          const SizedBox(width: 4),
          FilledButton(
            key: const ValueKey('bar-done'),
            style: small,
            onPressed: _done,
            child: Text(l.done),
          ),
        ],
        const SizedBox(width: 12),
      ],
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Material(type: MaterialType.transparency, child: _tray()),
          ),
          _bar(),
          Expanded(
            flex: 2,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              child: Text(
                _picked == null ? l.barHint : l.barPickSlot,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.mutedText),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
