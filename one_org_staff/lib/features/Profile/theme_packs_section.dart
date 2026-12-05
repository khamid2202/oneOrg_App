import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/app/theme_controller.dart';
import 'package:one_org_staff/app/theme_packs.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:one_org_staff/shared/app_toast.dart';
import 'package:one_org_staff/shared/selected_tick.dart';

/// Preferences → Themes, like the web's `ThemePacks.jsx`: "Off", the applied
/// pack's options, then every pack as a card. A pack downloads on tap and
/// stays on the phone until removed.
class ThemePacksSection extends StatefulWidget {
  const ThemePacksSection({super.key, required this.controller});

  final ThemeController controller;

  @override
  State<ThemePacksSection> createState() => _ThemePacksSectionState();
}

class _ThemePacksSectionState extends State<ThemePacksSection> {
  /// Null while loading; empty when it couldn't load.
  List<PackCatalogEntry>? _catalog;
  bool _failed = false;
  String? _busy;

  ThemeController get _c => widget.controller;

  @override
  void initState() {
    super.initState();
    _c.addListener(_changed);
    _load();
  }

  @override
  void dispose() {
    _c.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    try {
      final list = await _c.packSource.catalog();
      if (mounted) setState(() => _catalog = list);
    } catch (_) {
      if (mounted) {
        setState(() {
          _catalog = const [];
          _failed = true;
        });
      }
    }
  }

  Future<void> _pick(String id) async {
    if (_c.packs.containsKey(id)) return _c.applyPack(id);
    setState(() => _busy = id);
    try {
      await _c.installPack(id);
    } catch (_) {
      if (mounted) {
        showToast(context, AppLocalizations.of(context).packFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = appColorsOf(context);
    final language = Localizations.localeOf(context).languageCode;
    final active = _c.activePack;

    // Downloaded packs stay usable offline even if the catalog can't load.
    final items = [...?_catalog];
    for (final pack in _c.packs.values) {
      if (!items.any((i) => i.id == pack.id)) {
        items.add(PackCatalogEntry.of(pack));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ChoiceChip(
              key: const ValueKey('pack-off'),
              avatar: const Icon(Icons.block_rounded, size: 16),
              label: Text(l.packOff),
              selected: active == null,
              showCheckmark: false,
              onSelected: (_) => _c.applyPack(null),
            ),
            const Spacer(),
            if (_catalog == null)
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (_failed)
              Tooltip(
                message: l.packFailed,
                child: Icon(
                  Icons.wifi_off_rounded,
                  size: 18,
                  color: colors.mutedText,
                ),
              ),
          ],
        ),
        if (active != null) ...[
          const SizedBox(height: 12),
          _Customize(pack: active, controller: _c),
        ],
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, box) {
            final width = (box.maxWidth - 12) / 2;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final p in items)
                  SizedBox(
                    width: width,
                    child: _PackCard(
                      entry: p,
                      kept: _c.packs.containsKey(p.id),
                      on: active?.id == p.id,
                      dimmed: active != null && active.id != p.id,
                      busy: _busy == p.id,
                      dark: theme.brightness == Brightness.dark,
                      language: language,
                      onPick: () => _pick(p.id),
                      onRemove: () => _c.removePack(p.id),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The applied pack's options: photo, picture, glass, pattern, colours.
class _Customize extends StatelessWidget {
  const _Customize({required this.pack, required this.controller});

  final ThemePack pack;
  final ThemeController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final o = controller.packOptions;
    void set(PackOptions next) => controller.setPackOptions(next);
    final photo = o.photo.clamp(0, pack.photos.length);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pack.photos.isNotEmpty) ...[
            _Label(icon: Icons.photo_camera_outlined, text: l.packPhoto),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i <= pack.photos.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _PhotoChoice(
                      selected: photo == i,
                      onTap: () => set(o.copyWith(photo: i)),
                      child: i == 0
                          ? Icon(
                              Icons.hide_image_outlined,
                              size: 18,
                              color: colors.mutedText,
                            )
                          : Image.network(
                              packPhotoUrl(
                                pack.id,
                                pack.photos[i - 1].file,
                                small: true,
                              ),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (photo > 0)
            _Option(
              icon: Icons.photo_camera_outlined,
              label: l.packPhotoLevel,
              child: _Level(
                value: o.photoLevel,
                onChanged: (v) => set(o.copyWith(photoLevel: v)),
              ),
            ),
          if (pack.art != null)
            _Option(
              icon: Icons.emoji_nature_outlined,
              label: l.packPicture,
              child: Switch(
                value: o.picture,
                onChanged: (v) => set(o.copyWith(picture: v)),
              ),
            ),
          _Option(
            icon: Icons.layers_outlined,
            label: l.packGlass,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (o.glass)
                  _Level(
                    value: o.glassLevel,
                    onChanged: (v) => set(o.copyWith(glassLevel: v)),
                  ),
                Switch(
                  value: o.glass,
                  onChanged: (v) => set(o.copyWith(glass: v)),
                ),
              ],
            ),
          ),
          _Option(
            icon: Icons.grid_on_rounded,
            label: l.packPattern,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (o.pattern)
                  _Level(
                    value: o.strength,
                    onChanged: (v) => set(o.copyWith(strength: v)),
                  ),
                Switch(
                  value: o.pattern,
                  onChanged: (v) => set(o.copyWith(pattern: v)),
                ),
              ],
            ),
          ),
          if (o.pattern)
            _Option(
              icon: Icons.photo_size_select_small_rounded,
              label: l.packPatternSize,
              child: _Level(
                value: o.size,
                onChanged: (v) => set(o.copyWith(size: v)),
              ),
            ),
          _Option(
            icon: Icons.palette_outlined,
            label: l.packColors,
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              style: const ButtonStyle(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              segments: [
                ButtonSegment(
                  value: 'pack',
                  icon: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: pack.accent.gradient,
                    ),
                  ),
                  label: Text(l.packColorsPack),
                ),
                ButtonSegment(value: 'mine', label: Text(l.packColorsMine)),
              ],
              selected: {o.colors},
              onSelectionChanged: (v) => set(o.copyWith(colors: v.first)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Row(
      children: [
        Icon(icon, size: 16, color: colors.mutedText),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.icon, required this.label, required this.child});

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 44),
    child: Row(
      children: [
        Expanded(
          child: _Label(icon: icon, text: label),
        ),
        const SizedBox(width: 8),
        child,
      ],
    ),
  );
}

class _PhotoChoice extends StatelessWidget {
  const _PhotoChoice({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: selected ? 1 : 0.45,
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: colors.page,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colors.line),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(child: child),
                  if (selected)
                    const Positioned(
                      right: 3,
                      top: 3,
                      child: SelectedTick(size: 16),
                    ),
                ],
              ),
            ),
          ),
        ),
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
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: colors.mutedText.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var v = 0; v < 3; v++)
            Semantics(
              button: true,
              selected: value == v,
              label: '${v + 1}/3',
              child: GestureDetector(
                onTap: () => onChanged(v),
                child: Container(
                  width: 26,
                  height: 24,
                  alignment: Alignment.bottomCenter,
                  padding: const EdgeInsets.only(bottom: 4),
                  decoration: BoxDecoration(
                    color: value == v ? colors.card : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Container(
                    width: 10,
                    height: 6.0 + v * 5,
                    decoration: BoxDecoration(
                      color: value >= v
                          ? colors.accent.solid
                          : colors.mutedText.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// One pack in the gallery: photo and picture, name, tagline, state.
class _PackCard extends StatelessWidget {
  const _PackCard({
    required this.entry,
    required this.kept,
    required this.on,
    required this.dimmed,
    required this.busy,
    required this.dark,
    required this.language,
    required this.onPick,
    required this.onRemove,
  });

  final PackCatalogEntry entry;
  final bool kept;
  final bool on;

  /// Another pack is on: this one fades back so the chosen one stands out.
  final bool dimmed;
  final bool busy;
  final bool dark;
  final String language;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = appColorsOf(context);
    final bg = entry.swatch.length > 3 && dark
        ? entry.swatch[3]
        : entry.swatch[2];
    final thumb = entry.photos.isEmpty ? null : entry.photos.first;
    final badge = TextStyle(
      fontSize: 10,
      color: Colors.white,
      fontWeight: FontWeight.w500,
    );

    return Stack(
      children: [
        Semantics(
          button: true,
          selected: on,
          label: entry.name,
          child: GestureDetector(
            key: ValueKey('pack-${entry.id}'),
            onTap: busy ? null : onPick,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: dimmed ? 0.45 : 1,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colors.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AspectRatio(
                      aspectRatio: 5 / 3,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ColoredBox(color: bg),
                          if (thumb != null)
                            Image.network(
                              packPhotoUrl(entry.id, thumb, small: true),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                stops: const [0.18, 0.45, 0.85],
                                colors: [
                                  bg,
                                  bg.withValues(alpha: 0.8),
                                  bg.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: SizedBox(
                              height: 58,
                              child: SvgPicture.network(
                                packPictureUrl(entry.id),
                                errorBuilder: (_, _, _) =>
                                    const SizedBox.shrink(),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 6,
                            top: 6,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (busy)
                                    const SizedBox.square(
                                      dimension: 10,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  else if (on)
                                    const Icon(
                                      Icons.check_rounded,
                                      size: 11,
                                      color: Colors.white,
                                    )
                                  else if (kept)
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF34D399),
                                        shape: BoxShape.circle,
                                      ),
                                    )
                                  else
                                    const Icon(
                                      Icons.download_rounded,
                                      size: 11,
                                      color: Colors.white,
                                    ),
                                  if (!kept &&
                                      !busy &&
                                      entry.bytes != null) ...[
                                    const SizedBox(width: 3),
                                    Text(
                                      '${(entry.bytes! / 1024).round().clamp(1, 99999)} KB',
                                      style: badge,
                                    ),
                                  ],
                                  if (entry.photos.isNotEmpty) ...[
                                    const SizedBox(width: 5),
                                    const Icon(
                                      Icons.photo_camera_outlined,
                                      size: 11,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      '${entry.photos.length}',
                                      style: badge,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 7, 10, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [entry.swatch[0], entry.swatch[1]],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  entry.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            entry.taglineIn(language),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.mutedText,
                              height: 1.25,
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
        ),
        if (kept)
          Positioned(
            right: 4,
            top: 4,
            child: IconButton(
              key: ValueKey('pack-remove-${entry.id}'),
              onPressed: onRemove,
              tooltip: l.packRemove,
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withValues(alpha: 0.9),
                minimumSize: const Size(28, 28),
                padding: EdgeInsets.zero,
              ),
              icon: const Icon(
                Icons.close_rounded,
                size: 14,
                color: Colors.black87,
              ),
            ),
          ),
      ],
    );
  }
}
