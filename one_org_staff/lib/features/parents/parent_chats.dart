import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../app/theme.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/api_client.dart';
import '../../shared/sub_page.dart';
import 'chat_photo.dart';
import 'emoji_panel.dart';

typedef ParentsJson = Map<String, dynamic>;

/// The chat on screen, if any: its pushes are not drawn on top of it.
int? openParentChat;

String _clock(DateTime at) => DateFormat('HH:mm').format(at);

/// "14:05" today, else "13.11".
String _when(Object? at) {
  final d = DateTime.tryParse('$at')?.toLocal();
  if (d == null) return '';
  return isoDay(d) == isoDay(DateTime.now())
      ? _clock(d)
      : DateFormat('dd.MM').format(d);
}

/// The homeroom teacher's chats with parents, one per student
/// (`GET /chat/threads`).
class ParentChatsPage extends StatefulWidget {
  const ParentChatsPage({super.key, required this.api});
  final ApiClient api;

  @override
  State<ParentChatsPage> createState() => _ParentChatsPageState();
}

class _ParentChatsPageState extends State<ParentChatsPage> {
  List<ParentsJson>? _threads;
  Object? _error;
  String _search = '';
  Timer? _timer;
  bool _active = true;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _load();
    _lifecycle = AppLifecycleListener(
      onShow: () {
        _active = true;
        _load();
      },
      onHide: () => _active = false,
    );
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_active && (ModalRoute.of(context)?.isCurrent ?? true)) _load();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final rows = ApiClient.rows(await widget.api.get('/chat/threads'));
      if (!mounted) return;
      setState(() {
        _threads = rows;
        _error = null;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final term = _search.trim().toLowerCase();
    final rows = [
      for (final t in _threads ?? const <ParentsJson>[])
        if (personName(t).toLowerCase().contains(term)) t,
    ];
    return SubPage(
      title: l.parentsChats,
      body: _threads == null
          ? _error != null
                ? ErrorState(error: _error!, onRetry: _load)
                : const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                children: [
                  TextField(
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Icons.search_rounded),
                      hintText: l.search,
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                  const SizedBox(height: 8),
                  if (rows.isEmpty)
                    EmptyState(icon: Icons.forum_outlined, message: l.chatNone),
                  if (rows.isNotEmpty)
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (final (i, t) in rows.indexed) ...[
                            if (i > 0)
                              Divider(
                                height: 1,
                                color: appColorsOf(context).line,
                              ),
                            _row(context, t),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _row(BuildContext context, ParentsJson t) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final last = t['last_message'];
    final unread = asInt(t['unread_count']) ?? 0;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      leading: ParentsAvatar(name: personName(t), url: asStr(t['picture'])),
      title: Text(
        personName(t),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        last is Map
            ? '${last['sender_side'] == 'teacher' ? '${last['sender_name'] ?? ''}: ' : ''}${last['has_photo'] == true ? '📷 ${l.chatPhoto}' : last['body'] ?? ''}'
            : l.chatStart,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: unread > 0 ? null : colors.mutedText,
          fontWeight: unread > 0 ? FontWeight.w600 : null,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (last is Map)
            Text(
              _when(last['created_at']),
              style: TextStyle(fontSize: 12, color: colors.mutedText),
            ),
          const SizedBox(height: 4),
          if (unread > 0)
            Badge(label: Text('$unread'))
          else if (t['muted'] == true)
            Icon(
              Icons.notifications_off_outlined,
              size: 16,
              color: colors.mutedText,
            ),
        ],
      ),
      onTap: () async {
        await SubPage.push(
          context,
          ParentChatPage(
            api: widget.api,
            personId: asInt(t['person_id'])!,
            thread: t,
          ),
        );
        _load();
      },
    );
  }
}

/// "Mother", "Father", or "Parent" for anyone else.
String parentRelation(AppLocalizations l, Object? relation) =>
    switch ('${relation ?? ''}'.toLowerCase()) {
      'mother' => l.chatMother,
      'father' => l.chatFather,
      _ => l.chatParent,
    };

/// A student's photo, or their first letter.
class ParentsAvatar extends StatelessWidget {
  const ParentsAvatar({super.key, required this.name, this.url});
  final String name;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final colors = appColorsOf(context);
    return CircleAvatar(
      backgroundColor: colors.avatarPlaceholder,
      foregroundImage: url == null ? null : NetworkImage(url!),
      onForegroundImageError: url == null ? null : (_, _) {},
      child: Text(name.isEmpty ? '?' : name.characters.first),
    );
  }
}

/// A message typed here that the server hasn't confirmed yet.
class _Outgoing {
  _Outgoing(this.body, [this.photo]) : clientId = _uuid();
  final String clientId;

  /// Empty for a photo.
  final String body;
  final Uint8List? photo;
  final at = DateTime.now();
  String? error;
}

/// The chat with one student's parents: text and photos.
class ParentChatPage extends StatefulWidget {
  const ParentChatPage({
    super.key,
    required this.api,
    required this.personId,
    this.thread,
  });

  final ApiClient api;
  final int personId;

  /// The row of the list; looked up when opened from a push.
  final ParentsJson? thread;

  @override
  State<ParentChatPage> createState() => _ParentChatPageState();
}

class _ParentChatPageState extends State<ParentChatPage> {
  static const _maxLength = 2000;
  final _text = TextEditingController();
  late final _focus = FocusNode()..addListener(_onFocus);

  /// The emoji panel is open in the keyboard's place.
  bool _emojis = false;
  final _scroll = ScrollController();
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  ParentsJson? _thread;

  /// Saved messages, oldest first.
  List<ParentsJson> _messages = const [];
  final _outgoing = <_Outgoing>[];
  int _seen = 0;
  int _readUpTo = 0;
  bool _hasOlder = false;
  bool _loaded = false;
  bool _loadingOlder = false;
  bool _polling = false;
  bool _active = true;
  Object? _error;

  String get _path => '/chat/threads/${widget.personId}';
  static int _id(ParentsJson m) => asInt(m['id'])!;

  @override
  void initState() {
    super.initState();
    _thread = widget.thread;
    openParentChat = widget.personId;
    _lifecycle = AppLifecycleListener(
      onShow: () {
        _active = true;
        openParentChat = widget.personId;
        _poll();
      },
      onHide: () {
        _active = false;
        openParentChat = null;
      },
    );
    _scroll.addListener(() {
      if (_scroll.hasClients && _scroll.position.extentAfter < 300) {
        _loadOlder();
      }
    });
    _open();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) => _poll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    if (openParentChat == widget.personId) openParentChat = null;
    _text.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    setState(() => _error = null);
    if (_thread == null) unawaited(_findThread());
    try {
      final page = await widget.api.get('$_path/messages', {'limit': 50});
      if (!mounted) return;
      setState(() {
        _loaded = true;
        _hasOlder = _meta(page)['has_more'] == true;
        _merge(page);
      });
      _markRead();
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _findThread() async {
    try {
      final rows = ApiClient.rows(await widget.api.get('/chat/threads'));
      final mine = rows
          .where((t) => asInt(t['person_id']) == widget.personId)
          .firstOrNull;
      if (mounted && mine != null) setState(() => _thread = mine);
    } catch (_) {
      // Only the name is missing.
    }
  }

  static ParentsJson _meta(dynamic body) {
    final meta = body is Map ? body['meta'] : null;
    return meta is Map ? Map<String, dynamic>.from(meta) : const {};
  }

  /// Puts new rows in, whichever request they came from, each one once.
  void _merge(dynamic body) => _mergeRows(ApiClient.rows(body), _meta(body));

  void _mergeRows(List<ParentsJson> rows, [ParentsJson meta = const {}]) {
    final byId = {for (final m in _messages) _id(m): m};
    for (final m in rows) {
      byId[_id(m)] = m;
      _outgoing.removeWhere((o) => o.clientId == m['client_id']);
    }
    _messages = [for (final id in byId.keys.toList()..sort()) byId[id]!];
    final seen = asInt(meta['seen_message_id']) ?? 0;
    if (seen > _seen) _seen = seen;
  }

  Future<void> _poll() async {
    if (!_loaded || _polling || !_active || !mounted) return;
    _polling = true;
    try {
      final page = await widget.api.get('$_path/messages', {
        'limit': 50,
        'after_id': _messages.isEmpty ? 0 : _id(_messages.last),
      });
      if (!mounted) return;
      final before = (_messages.length, _seen, _outgoing.length);
      _merge(page);
      if (before != (_messages.length, _seen, _outgoing.length)) {
        setState(() {});
      }
      _markRead();
    } catch (_) {
      // The next try is four seconds away.
    } finally {
      _polling = false;
    }
  }

  Future<void> _loadOlder() async {
    if (!_hasOlder || _loadingOlder || _messages.isEmpty) return;
    _loadingOlder = true;
    try {
      final page = await widget.api.get('$_path/messages', {
        'limit': 50,
        'before_id': _id(_messages.first),
      });
      if (!mounted) return;
      setState(() {
        _hasOlder = _meta(page)['has_more'] == true;
        _merge(page);
      });
    } catch (_) {
      // Scrolling again asks again.
    } finally {
      _loadingOlder = false;
    }
  }

  Future<void> _markRead() async {
    final theirs = _messages.where((m) => m['mine'] != true).lastOrNull;
    if (theirs == null || !_active) return;
    final last = _id(theirs);
    if (last <= _readUpTo) return;
    final before = _readUpTo;
    _readUpTo = last;
    try {
      await widget.api.post('$_path/read', {'last_message_id': last});
    } catch (_) {
      _readUpTo = before;
    }
  }

  void _send() {
    final body = _text.text.trim();
    if (body.isEmpty) return;
    final message = _Outgoing(body);
    _outgoing.add(message);
    _text.clear();
    _deliver(message);
  }

  Future<void> _sendPhotos() async {
    final l = AppLocalizations.of(context);
    final List<Uint8List> photos;
    try {
      photos = await chooseChatPhotos(
        context,
        cameraLabel: l.chatCamera,
        galleryLabel: l.chatGallery,
        sendLabel: l.chatSend,
      );
    } catch (_) {
      if (mounted) toast(context, l.chatNoPhotoAccess);
      return;
    }
    if (!mounted || photos.isEmpty) return;
    final messages = [for (final p in photos) _Outgoing('', p)];
    setState(() => _outgoing.addAll(messages));
    // One after another, so they arrive in this order.
    for (final m in messages) {
      if (!mounted) return;
      await _deliver(m);
    }
  }

  /// Sends a message, or sends it again: the server saves it once.
  Future<void> _deliver(_Outgoing message) async {
    final failed = AppLocalizations.of(context).chatNotSent;
    setState(() => message.error = null);
    if (_scroll.hasClients) _scroll.jumpTo(0);
    try {
      final photo = message.photo;
      final sent = ApiClient.one(
        photo == null
            ? await widget.api.post('$_path/messages', {
                'client_id': message.clientId,
                'body': message.body,
              })
            : await widget.api.upload(
                '$_path/photos',
                {'client_id': message.clientId},
                photo,
                filename: 'photo.jpg',
              ),
      );
      if (photo != null) rememberChatPhoto(_photoKey(sent), photo);
      if (!mounted) return;
      setState(() {
        _mergeRows([sent]);
        _outgoing.remove(message);
      });
      // Someone may have written in between: the poll only asks for what is
      // after the newest id, so read the last page once.
      final page = await widget.api.get('$_path/messages', {'limit': 50});
      if (mounted) setState(() => _merge(page));
    } catch (e) {
      if (!mounted || !_outgoing.contains(message)) return;
      setState(() => message.error = errorText(e, failed));
    }
  }

  String _photoKey(ParentsJson m) => '${widget.personId}/${m['id']}';

  Future<void> _toggleMute() async {
    final l = AppLocalizations.of(context);
    final muted = _thread?['muted'] != true;
    try {
      await widget.api.patch('$_path/mute', {'muted': muted});
      if (!mounted) return;
      setState(() => _thread = {...?_thread, 'muted': muted});
      toast(context, muted ? l.chatMuted : l.chatUnmuted);
    } catch (e) {
      if (mounted) toast(context, errorText(e, l.loadFailed));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final muted = _thread?['muted'] == true;
    final name = personName(_thread);
    return SubPage(
      title: name.isEmpty ? l.parentsChats : name,
      actions: [
        if (_thread != null)
          IconButton(
            tooltip: muted ? l.chatUnmute : l.chatMute,
            onPressed: _toggleMute,
            icon: Icon(
              muted
                  ? Icons.notifications_off_outlined
                  : Icons.notifications_none_rounded,
            ),
          ),
      ],
      body: !_loaded
          ? _error != null
                ? ErrorState(error: _error!, onRetry: _open)
                : const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(child: _list(context)),
                _composer(context),
              ],
            ),
    );
  }

  Widget _list(BuildContext context) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final note = TextStyle(fontSize: 12, color: colors.mutedText);
    final rows = <Widget>[
      for (final o in _outgoing.reversed)
        _bubble(
          context,
          body: o.body,
          at: o.at,
          mine: true,
          icon: o.error == null ? Icons.schedule : Icons.error_outline,
          error: o.error,
          onRetry: o.error == null ? null : () => _deliver(o),
          photo: o.photo == null
              ? null
              : ChatPhoto(
                  key: ValueKey(o.clientId),
                  label: l.chatPhoto,
                  bytes: o.photo,
                  onTap: o.error == null ? null : () => _deliver(o),
                ),
        ),
    ];
    for (var i = _messages.length - 1; i >= 0; i--) {
      final m = _messages[i];
      final at =
          DateTime.tryParse('${m['created_at']}')?.toLocal() ?? DateTime.now();
      final prev = i > 0 ? _messages[i - 1] : null;
      final prevAt = DateTime.tryParse('${prev?['created_at']}')?.toLocal();
      final newDay = prevAt == null || isoDay(prevAt) != isoDay(at);
      final mine = m['mine'] == true;
      final sameSender =
          !newDay &&
          prev?['sender_name'] == m['sender_name'] &&
          prev?['mine'] != true;
      rows.add(
        _bubble(
          context,
          body: '${m['body'] ?? ''}',
          photo: m['has_photo'] != true
              ? null
              : ChatPhoto(
                  key: ValueKey(m['id']),
                  label: l.chatPhoto,
                  photoKey: _photoKey(m),
                  load: () => widget.api.bytes('$_path/photos/${m['id']}'),
                ),
          at: at,
          mine: mine,
          sender: mine || sameSender ? null : _sender(l, m),
          icon: !mine
              ? null
              : _id(m) <= _seen
              ? Icons.done_all
              : Icons.done,
        ),
      );
      if (newDay) {
        rows.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              isoDay(at) == isoDay(DateTime.now())
                  ? l.today
                  : DateFormat('dd.MM.yyyy').format(at),
              textAlign: TextAlign.center,
              style: note,
            ),
          ),
        );
      }
    }
    rows.add(
      Padding(
        padding: const EdgeInsets.all(16),
        child: _hasOlder
            ? const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : Text(l.chatAbout, textAlign: TextAlign.center, style: note),
      ),
    );
    return ListView(
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: rows,
    );
  }

  static String _sender(AppLocalizations l, ParentsJson m) {
    final name = '${m['sender_name'] ?? ''}';
    return m['sender_side'] == 'teacher'
        ? '$name · ${l.chatTeacher}'
        : '$name · ${parentRelation(l, m['sender_relation'])}';
  }

  Widget _bubble(
    BuildContext context, {
    required String body,
    required DateTime at,
    required bool mine,
    String? sender,
    IconData? icon,
    String? error,
    VoidCallback? onRetry,
    Widget? photo,
  }) {
    final l = AppLocalizations.of(context);
    final colors = appColorsOf(context);
    final ink = mine ? colors.softText : null;
    final soft = mine
        ? colors.softText.withValues(alpha: 0.75)
        : colors.mutedText;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: min(MediaQuery.sizeOf(context).width * 0.8, 520),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: mine
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              if (sender != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
                  child: Text(
                    sender,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.mutedText,
                    ),
                  ),
                ),
              GestureDetector(
                onTap: onRetry,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                  decoration: BoxDecoration(
                    color: mine ? colors.softBg : colors.card,
                    border: Border.all(
                      color: mine ? colors.border : colors.line,
                    ),
                    borderRadius: BorderRadius.circular(16).copyWith(
                      bottomRight: mine ? const Radius.circular(4) : null,
                      bottomLeft: mine ? null : const Radius.circular(4),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      photo ??
                          SelectableText(
                            body,
                            onTap: onRetry,
                            style: TextStyle(fontSize: 15, color: ink),
                          ),
                      const SizedBox(height: 2),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _clock(at),
                            style: TextStyle(fontSize: 11, color: soft),
                          ),
                          if (icon != null) ...[
                            const SizedBox(width: 4),
                            Icon(icon, size: 14, color: soft),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 0),
                  child: Text(
                    '$error ${l.chatTapRetry}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleEmojis() {
    if (_emojis) {
      _focus.requestFocus(); // the keyboard comes back, the panel goes
    } else {
      _focus.unfocus();
      setState(() => _emojis = true);
    }
  }

  void _onFocus() {
    if (_focus.hasFocus && _emojis) setState(() => _emojis = false);
  }

  Widget _composer(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 8, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  focusNode: _focus,
                  minLines: 1,
                  maxLines: 5,
                  maxLength: _maxLength,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: l.chatHint,
                    counterText: '',
                    prefixIcon: IconButton(
                      tooltip: _emojis ? l.chatKeyboard : l.chatEmojis,
                      onPressed: _toggleEmojis,
                      icon: Icon(
                        _emojis
                            ? Icons.keyboard_outlined
                            : Icons.emoji_emotions_outlined,
                      ),
                    ),
                    suffixIcon: IconButton(
                      tooltip: l.chatPhoto,
                      onPressed: _sendPhotos,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              ValueListenableBuilder(
                valueListenable: _text,
                builder: (context, value, _) => IconButton(
                  tooltip: l.chatSend,
                  onPressed: value.text.trim().isEmpty ? null : _send,
                  icon: const Icon(Icons.send_rounded),
                  color: appColorsOf(context).accent.solid,
                ),
              ),
            ],
          ),
        ),
        if (_emojis) EmojiPanel(controller: _text, max: _maxLength),
      ],
    );
  }
}

/// A random (version 4) UUID.
String _uuid() {
  final r = Random.secure();
  final b = [for (var i = 0; i < 16; i++) r.nextInt(256)];
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}
