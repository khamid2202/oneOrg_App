import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../app/theme_controller.dart';
import '../../app/theme_packs.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/sub_page.dart';

/// Settings → Themes, like the web's: an Off chip, the applied pack's
/// options, and a card per pack. A pack downloads on tap and stays on the
/// phone until removed.
class ThemePacksView extends StatefulWidget {
  const ThemePacksView({super.key, required this.controller});

  final ThemeController controller;

  @override
  State<ThemePacksView> createState() => _ThemePacksViewState();
}

class _ThemePacksViewState extends State<ThemePacksView> {
  /// Null while loading, false when it couldn't load.
  Object? _catalog;
  String? _busy;

  ThemeController get _theme => widget.controller;

  @override
  void initState() {
    super.initState();
    _theme.packCatalog().then(
      (list) => mounted ? setState(() => _catalog = list) : null,
      onError: (_) => mounted ? setState(() => _catalog = false) : null,
    );
  }

  Future<void> _pick(String id) async {
    if (_theme.packs.containsKey(id)) return _theme.applyPack(id);
    setState(() => _busy = id);
    try {
      await _theme.installPack(id);
    } catch (_) {
      if (mounted) toast(context, AppLocalizations.of(context).packsFailed);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final language = Localizations.localeOf(context).languageCode;
    return ListenableBuilder(
      listenable: _theme,
      builder: (context, _) {
        // Downloaded packs stay usable offline even if the catalog can't load.
        final items = [
          ...?(_catalog is List ? _catalog as List<PackSummary> : null),
        ];
        for (final p in _theme.packs.values) {
          if (!items.any((i) => i.id == p.id)) items.add(p.summary);
        }
        final active = _theme.pack;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ChoiceChip(
                  key: const ValueKey('pack-off'),
                  avatar: const Icon(Icons.block_rounded, size: 16),
                  label: Text(l.packsOff),
                  selected: _theme.packId == null,
                  onSelected: (_) => _theme.applyPack(null),
                ),
                const Spacer(),
                if (_catalog == null)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                if (_catalog == false)
                  Tooltip(
                    message: l.packsFailed,
                    child: Icon(
                      Icons.wifi_off_rounded,
                      size: 18,
                      color: colors.mutedText,
                    ),
                  ),
              ],
            ),
            if (active != null) ...[
              const SizedBox(height: 10),
              _Customize(controller: _theme, pack: active),
            ],
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                for (final p in items)
                  _PackCard(
                    pack: p,
                    language: language,
                    kept: _theme.packs.containsKey(p.id),
                    on: _theme.packId == p.id,
                    busy: _busy == p.id,
                    onPick: _busy == null ? () => _pick(p.id) : null,
                    onRemove: () => _theme.removePack(p.id),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// The applied pack's options: which photo, how strong, ice glass, colors.
class _Customize extends StatelessWidget {
  const _Customize({required this.controller, required this.pack});

  final ThemeController controller;
  final ThemePack pack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final look = controller.look;
    final photo = look.photo.clamp(0, pack.photos.length);
    void set(PackLook next) => controller.setLook(next);

    Widget thumb({
      required bool selected,
      required Widget child,
      required VoidCallback onTap,
      Key? key,
    }) => InkWell(
      key: key,
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? colors.accent.solid : colors.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: AspectRatio(aspectRatio: 4 / 3, child: child),
      ),
    );

    Widget row(IconData icon, String label, Widget trailing) => SizedBox(
      height: 44,
      child: Row(
        children: [
          Icon(icon, size: 18, color: colors.mutedText),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          trailing,
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        children: [
          if (pack.photos.isNotEmpty)
            Row(
              children: [
                for (var i = 0; i <= pack.photos.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: thumb(
                      key: ValueKey('pack-photo-$i'),
                      selected: photo == i,
                      onTap: () => set(look.copyWith(photo: i)),
                      child: i == 0
                          ? Icon(
                              Icons.hide_image_outlined,
                              color: colors.mutedText,
                            )
                          : Tooltip(
                              message:
                                  '${pack.photos[i - 1].title} · ${pack.photos[i - 1].license}',
                              child: Image.network(
                                packPhotoUrl(
                                  pack.id,
                                  pack.photos[i - 1].file,
                                  small: true,
                                ),
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Icon(
                                  Icons.image_outlined,
                                  color: colors.mutedText,
                                ),
                              ),
                            ),
                    ),
                  ),
                ],
              ],
            ),
          if (photo > 0)
            row(
              Icons.wb_sunny_outlined,
              l.packsPhotoLevel,
              _Level(
                value: look.photoLevel,
                onChanged: (v) => set(look.copyWith(photoLevel: v)),
              ),
            ),
          row(
            Icons.layers_outlined,
            l.packsGlass,
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (look.glass)
                  _Level(
                    value: look.glassLevel,
                    onChanged: (v) => set(look.copyWith(glassLevel: v)),
                  ),
                Switch(
                  key: const ValueKey('pack-glass'),
                  value: look.glass,
                  onChanged: (v) => set(look.copyWith(glass: v)),
                ),
              ],
            ),
          ),
          row(
            Icons.palette_outlined,
            l.packsColors,
            SegmentedButton<String>(
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: [
                ButtonSegment(
                  value: 'pack',
                  label: Text(l.packsColorsPack),
                  icon: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: pack.accent.gradient,
                    ),
                  ),
                ),
                ButtonSegment(value: 'mine', label: Text(l.packsColorsMine)),
              ],
              selected: {look.colors},
              onSelectionChanged: (v) => set(look.copyWith(colors: v.first)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Three bars of rising height: a wordless low / mid / high picker.
class _Level extends StatelessWidget {
  const _Level({required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var v = 0; v < 3; v++)
          Semantics(
            selected: value == v,
            label: '${v + 1}/3',
            child: InkWell(
              onTap: () => onChanged(v),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 6),
                child: Container(
                  width: 10,
                  height: 8 + v * 6,
                  decoration: BoxDecoration(
                    color: value >= v ? colors.accent.solid : colors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// One pack: its photo, name and one line, with a small state badge.
class _PackCard extends StatelessWidget {
  const _PackCard({
    required this.pack,
    required this.language,
    required this.kept,
    required this.on,
    required this.busy,
    required this.onPick,
    required this.onRemove,
  });

  final PackSummary pack;
  final String language;
  final bool kept;
  final bool on;
  final bool busy;
  final VoidCallback? onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final gradient = LinearGradient(colors: pack.swatch.take(2).toList());
    final photo = pack.photos.isEmpty ? null : pack.photos.first;
    return Stack(
      children: [
        Positioned.fill(
          child: Material(
            color: colors.card,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: on ? colors.accent.solid : colors.line,
                width: on ? 2 : 1,
              ),
            ),
            child: InkWell(
              key: ValueKey('pack-${pack.id}'),
              onTap: onPick,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(gradient: gradient),
                        ),
                        if (photo != null)
                          Image.network(
                            packPhotoUrl(pack.id, photo, small: true),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 4,
                          child: DecoratedBox(
                            decoration: BoxDecoration(gradient: gradient),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          bottom: 10,
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.black45,
                            child: busy
                                ? const SizedBox(
                                    width: 12,
                                    height: 12,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(
                                    on
                                        ? Icons.check_rounded
                                        : kept
                                        ? Icons.circle
                                        : Icons.download_rounded,
                                    size: on || !kept ? 14 : 8,
                                    color: kept && !on
                                        ? Colors.greenAccent
                                        : Colors.white,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pack.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          pack.taglineIn(language),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: colors.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (kept)
          Positioned(
            top: 4,
            right: 4,
            child: IconButton.filledTonal(
              key: ValueKey('pack-remove-${pack.id}'),
              tooltip: '${l.packsRemove}: ${pack.name}',
              visualDensity: VisualDensity.compact,
              iconSize: 14,
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded),
            ),
          ),
      ],
    );
  }
}
