import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/features/auth/data/passkey_service.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:one_org_staff/shared/app_toast.dart';

/// What Profile's Passkeys screen can do; the same endpoints as the web's
/// Settings → Passkeys (docs/staff/sign-in.md).
class ProfilePasskeys {
  const ProfilePasskeys({
    required this.list,
    required this.add,
    required this.rename,
    required this.remove,
  });

  final Future<List<StaffPasskey>> Function() list;

  /// Opens the system sheet; throws [PasskeyCancelled] if it is closed.
  final Future<void> Function() add;
  final Future<void> Function(String id, String name) rename;
  final Future<void> Function(String id) remove;
}

/// The server keeps at most this many per person.
const _maxPasskeys = 10;

/// The account's passkeys, one compact row each, with Add at the bottom.
class PasskeysSection extends StatefulWidget {
  const PasskeysSection({super.key, required this.passkeys});

  final ProfilePasskeys passkeys;

  @override
  State<PasskeysSection> createState() => _PasskeysSectionState();
}

class _PasskeysSectionState extends State<PasskeysSection> {
  List<StaffPasskey>? _items;
  bool _failed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final items = await widget.passkeys.list();
      if (mounted) setState(() => _items = items);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _toast(String message, [ToastKind kind = ToastKind.error]) =>
      showToast(context, message, kind: kind);

  Future<void> _add() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await widget.passkeys.add();
      if (!mounted) return;
      _toast(l.passkeyAdded, ToastKind.success);
      await _load();
    } on PasskeyCancelled {
      // Closed the system sheet: nothing to say.
    } catch (e) {
      if (!mounted) return;
      _toast(switch (passkeyProblemOf(e)) {
        PasskeyProblem.alreadyOnDevice => l.passkeyAlreadyHere,
        PasskeyProblem.unavailable => l.passkeyUnavailable,
        _ => l.passkeyAddFailed,
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _rename(StaffPasskey key) async {
    final l = AppLocalizations.of(context);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _RenameDialog(initial: key.name),
    );
    if (name == null || name.isEmpty || name == key.name) return;
    try {
      await widget.passkeys.rename(key.id, name);
      if (mounted) await _load();
    } catch (_) {
      if (mounted) _toast(l.passkeyChangeFailed);
    }
  }

  Future<void> _remove(StaffPasskey key) async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.passkeyRemoveTitle),
        content: Text(l.passkeyRemoveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.passkeyRemove),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await widget.passkeys.remove(key.id);
      if (!mounted) return;
      _toast(l.passkeyRemoved, ToastKind.success);
      await _load();
    } catch (_) {
      if (mounted) _toast(l.passkeyChangeFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = appColorsOf(context);
    final items = _items;
    final full = (items?.length ?? 0) >= _maxPasskeys;

    final Widget body;
    if (_failed) {
      body = Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(child: Text(l.passkeyLoadFailed)),
            TextButton(onPressed: _load, child: Text(l.retry)),
          ],
        ),
      );
    } else if (items == null) {
      body = const Padding(
        padding: EdgeInsets.all(20),
        child: Center(
          child: SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    } else if (items.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          l.passkeyNone,
          style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText),
        ),
      );
    } else {
      body = Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) Divider(height: 2, thickness: 2, color: colors.page),
            _PasskeyRow(
              passkey: items[i],
              onRename: () => _rename(items[i]),
              onRemove: () => _remove(items[i]),
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.passkeysHint,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 13,
            color: colors.mutedText,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.line),
          ),
          child: body,
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy || full || items == null ? null : _add,
          icon: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_rounded),
          label: Text(l.passkeyAdd),
        ),
        if (full)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l.passkeyLimit(_maxPasskeys),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.mutedText,
              ),
            ),
          ),
      ],
    );
  }
}

class _PasskeyRow extends StatelessWidget {
  const _PasskeyRow({
    required this.passkey,
    required this.onRename,
    required this.onRemove,
  });

  final StaffPasskey passkey;
  final VoidCallback onRename;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = appColorsOf(context);
    final locale = Localizations.localeOf(context).toString();
    String date(DateTime d) => DateFormat('d MMM y', locale).format(d);
    final used = passkey.lastUsedAt;
    final detail = [
      if (passkey.synced) l.passkeySynced,
      used == null ? l.passkeyNeverUsed : l.passkeyLastUsed(date(used)),
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 4, 6),
      child: Row(
        children: [
          Icon(Icons.fingerprint_rounded, size: 20, color: colors.mutedText),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  passkey.name.isEmpty ? l.passkeyUnnamed : passkey.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(fontSize: 15),
                ),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    color: colors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<bool>(
            icon: Icon(Icons.more_vert_rounded, color: colors.mutedText),
            onSelected: (rename) => rename ? onRename() : onRemove(),
            itemBuilder: (context) => [
              PopupMenuItem(value: true, child: Text(l.passkeyRename)),
              PopupMenuItem(
                value: false,
                child: Text(
                  l.passkeyRemove,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Owns its text controller, so it lives as long as the closing animation.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.passkeyRename),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 60,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(hintText: l.passkeyNameHint),
        onSubmitted: (v) => Navigator.pop(context, v.trim()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text(l.passkeySave),
        ),
      ],
    );
  }
}
