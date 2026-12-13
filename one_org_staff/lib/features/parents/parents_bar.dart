import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../shared/api_client.dart';
import '../../shared/sub_page.dart';
import 'absence_reports.dart';
import 'parent_chats.dart';

/// On My Class: the chats with parents and the absences they reported, each
/// with its count. A button the server doesn't have yet doesn't show.
class ParentsBar extends StatefulWidget {
  const ParentsBar({super.key, required this.api});
  final ApiClient api;

  @override
  State<ParentsBar> createState() => _ParentsBarState();
}

class _ParentsBarState extends State<ParentsBar> {
  int? _unread;
  int? _unseen;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _load();
    _lifecycle = AppLifecycleListener(onResume: _load);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final [unread, unseen] = await Future.wait([
      () async {
        try {
          final body = await widget.api.get('/chat/unread-count');
          return body is Map ? asInt(body['unread_count']) : null;
        } catch (_) {
          return _unread;
        }
      }(),
      () async {
        try {
          final body = await widget.api.get('/absence-reports');
          if (body is! Map || body['result'] is! List) return null;
          return ApiClient.rows(body)
              .where((r) => r['seen_at'] == null && r['can_confirm'] == true)
              .length;
        } catch (_) {
          return _unseen;
        }
      }(),
    ]);
    if (!mounted) return;
    setState(() {
      _unread = unread;
      _unseen = unseen;
    });
  }

  Future<void> _open(Widget page) async {
    await SubPage.push(context, page);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_unread == null && _unseen == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    Widget button(IconData icon, String label, int count, Widget page) =>
        Expanded(
          child: AppCard(
            onTap: () => _open(page),
            child: Row(
              children: [
                Icon(icon, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (count > 0) Badge(label: Text('$count')),
              ],
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_unread case final n?)
              button(
                Icons.forum_outlined,
                l.parentsChats,
                n,
                ParentChatsPage(api: widget.api),
              ),
            if (_unread != null && _unseen != null) const SizedBox(width: 8),
            if (_unseen case final n?)
              button(
                Icons.event_busy_outlined,
                l.absenceReports,
                n,
                AbsenceReportsPage(api: widget.api),
              ),
          ],
        ),
      ),
    );
  }
}
