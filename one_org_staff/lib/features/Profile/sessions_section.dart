import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/app_toast.dart';
import '../auth/domain/auth_repository.dart';

/// One signed-in device or browser (`GET /auth/account/sessions`).
class SignInSession {
  const SignInSession({
    required this.id,
    required this.current,
    this.createdAt,
  });

  factory SignInSession.fromJson(Map<String, dynamic> json) => SignInSession(
    id: json['id'] is num
        ? (json['id'] as num).toInt()
        : int.parse('${json['id']}'),
    current: json['current'] == true,
    createdAt: DateTime.tryParse('${json['created_at']}')?.toLocal(),
  );

  final int id;
  final bool current;
  final DateTime? createdAt;
}

/// What Security → Sessions needs from the API.
class ProfileSessions {
  const ProfileSessions({
    required this.list,
    required this.revoke,
    required this.revokeOthers,
  });

  /// Newest first; `current` is this phone.
  final Future<List<SignInSession>> Function() list;

  /// Signs out one other session.
  final Future<void> Function(int id) revoke;

  /// Signs out every session but this one; returns how many ended.
  final Future<int> Function() revokeOthers;
}

/// Security → Sessions: every device signed in to this account, with Revoke
/// and Sign out others — the web's Sessions pane.
class SessionsSection extends StatefulWidget {
  const SessionsSection({super.key, required this.sessions});

  final ProfileSessions sessions;

  @override
  State<SessionsSection> createState() => _SessionsSectionState();
}

class _SessionsSectionState extends State<SessionsSection> {
  List<SignInSession>? _list;
  bool _loading = false;
  bool _signingOut = false;
  final _revoking = <int>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  String _error(Object e, String fallback) =>
      e is AuthFailure && e.message.trim().isNotEmpty ? e.message : fallback;

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await widget.sessions.list();
      if (mounted) setState(() => _list = list);
    } catch (e) {
      if (!mounted) return;
      setState(() => _list ??= const []);
      showToast(
        context,
        _error(e, AppLocalizations.of(context).sessionsLoadFailed),
        kind: ToastKind.error,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _revoke(SignInSession session) async {
    final l = AppLocalizations.of(context);
    setState(() => _revoking.add(session.id));
    try {
      await widget.sessions.revoke(session.id);
      if (!mounted) return;
      setState(
        () => _list = [
          for (final s in _list ?? const <SignInSession>[])
            if (s.id != session.id) s,
        ],
      );
      showToast(context, l.sessionsRevoked, kind: ToastKind.success);
    } catch (e) {
      if (mounted) {
        showToast(
          context,
          _error(e, l.sessionsRevokeFailed),
          kind: ToastKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _revoking.remove(session.id));
    }
  }

  Future<void> _signOutOthers() async {
    final l = AppLocalizations.of(context);
    setState(() => _signingOut = true);
    try {
      final count = await widget.sessions.revokeOthers();
      if (!mounted) return;
      setState(
        () => _list = [
          for (final s in _list ?? const <SignInSession>[])
            if (s.current) s,
        ],
      );
      showToast(
        context,
        l.sessionsOthersSignedOut(count),
        kind: ToastKind.success,
      );
    } catch (e) {
      if (mounted) {
        showToast(
          context,
          _error(e, l.sessionsRevokeFailed),
          kind: ToastKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final list = _list;
    final others = (list ?? const []).where((s) => !s.current).length;
    final locale = Localizations.localeOf(context).toString();
    const red = Color(0xFFDC2626);

    return Column(
      key: const ValueKey('sessions-section'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.sessionsDescription,
          style: TextStyle(fontSize: 13, color: colors.mutedText),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Text(
                l.sessionsCount(list?.length ?? 0),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              tooltip: l.sessionsRefresh,
              onPressed: _loading ? null : _load,
              icon: const Icon(Icons.refresh_rounded, size: 20),
            ),
            if (others > 0)
              TextButton.icon(
                key: const ValueKey('sessions-sign-out-others'),
                style: TextButton.styleFrom(foregroundColor: red),
                onPressed: _signingOut ? null : _signOutOthers,
                icon: _signingOut
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.logout_rounded, size: 16),
                label: Text(l.sessionsSignOutOthers),
              ),
          ],
        ),
        if (list == null)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (list.isEmpty)
          Text(l.sessionsEmpty, style: TextStyle(color: colors.mutedText))
        else
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: colors.line),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                for (var i = 0; i < list.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: colors.line),
                  ListTile(
                    dense: true,
                    leading: CircleAvatar(
                      radius: 14,
                      backgroundColor: list[i].current
                          ? const Color(0x1A10B981)
                          : colors.softBg,
                      child: Icon(
                        Icons.devices_rounded,
                        size: 15,
                        color: list[i].current
                            ? const Color(0xFF059669)
                            : colors.mutedText,
                      ),
                    ),
                    title: Row(
                      children: [
                        Flexible(child: Text(l.sessionsName(list[i].id))),
                        if (list[i].current) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x1A10B981),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              l.sessionsThisDevice,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF047857),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    subtitle: Text(
                      [
                        l.sessionsActive,
                        if (list[i].createdAt != null)
                          DateFormat.yMMMd(
                            locale,
                          ).add_Hm().format(list[i].createdAt!),
                      ].join(' · '),
                    ),
                    trailing: list[i].current
                        ? null
                        : TextButton(
                            style: TextButton.styleFrom(foregroundColor: red),
                            onPressed: _revoking.contains(list[i].id)
                                ? null
                                : () => _revoke(list[i]),
                            child: Text(l.sessionsRevoke),
                          ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
