import 'package:flutter/material.dart';

import 'package:one_org_staff/app/theme.dart';
import 'package:one_org_staff/features/auth/data/google_auth_service.dart';
import 'package:one_org_staff/features/auth/domain/auth_repository.dart';
import 'package:one_org_staff/features/auth/presentation/google_mark.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:one_org_staff/shared/app_toast.dart';

/// What Profile's Google row can do; the web's Settings → Sign-in methods.
class ProfileGoogle {
  const ProfileGoogle({
    required this.linked,
    required this.link,
    required this.unlink,
  });

  final Future<LinkedGoogle?> Function() linked;

  /// Opens Google's account picker; throws [GoogleCancelled] if it is closed.
  final Future<void> Function() link;
  final Future<void> Function() unlink;
}

/// One card: the linked Google account with Remove, or Link Google.
class GoogleLinkSection extends StatefulWidget {
  const GoogleLinkSection({super.key, required this.google});

  final ProfileGoogle google;

  @override
  State<GoogleLinkSection> createState() => _GoogleLinkSectionState();
}

class _GoogleLinkSectionState extends State<GoogleLinkSection> {
  bool _loaded = false;
  bool _failed = false;
  bool _busy = false;
  LinkedGoogle? _linked;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final linked = await widget.google.linked();
      if (mounted) {
        setState(() {
          _linked = linked;
          _loaded = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _link() async {
    final l = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await widget.google.link();
      if (!mounted) return;
      showToast(context, l.googleLinked, kind: ToastKind.success);
      await _load();
    } on GoogleCancelled {
      // Closed the picker: nothing to say.
    } catch (e) {
      if (!mounted) return;
      // The server explains a Google account already linked elsewhere.
      showToast(
        context,
        e is AuthFailure ? e.message : l.googleLinkFailed,
        kind: ToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _unlink() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.googleRemoveTitle),
        content: Text(l.googleRemoveBody),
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
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.google.unlink();
      if (!mounted) return;
      showToast(context, l.googleRemoved, kind: ToastKind.success);
      await _load();
    } catch (_) {
      if (mounted) {
        showToast(context, l.googleLinkFailed, kind: ToastKind.error);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = appColorsOf(context);
    final linked = _linked;

    final Widget trailing;
    if (_failed) {
      trailing = TextButton(onPressed: _load, child: Text(l.retry));
    } else if (!_loaded || _busy) {
      trailing = const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2.2),
        ),
      );
    } else if (linked == null) {
      trailing = TextButton(
        key: const ValueKey('google-link'),
        onPressed: _link,
        child: Text(l.googleLink),
      );
    } else {
      trailing = TextButton(
        key: const ValueKey('google-unlink'),
        onPressed: _unlink,
        style: TextButton.styleFrom(foregroundColor: theme.colorScheme.error),
        child: Text(l.passkeyRemove),
      );
    }

    final detail = _failed
        ? l.googleLoadFailed
        : linked == null
        ? l.googleNotLinkedHint
        : (linked.email?.isNotEmpty ?? false)
        ? linked.email!
        : l.googleLinkedHint;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.line),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Row(
        children: [
          const GoogleMark(size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Google',
                  style: theme.textTheme.bodyLarge?.copyWith(fontSize: 15),
                ),
                Text(
                  detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    color: colors.mutedText,
                  ),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
