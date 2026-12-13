import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:one_org_staff/features/parents/chat_photo.dart';
import 'package:one_org_staff/features/parents/emoji_panel.dart';
import 'package:one_org_staff/features/parents/parents_bar.dart';
import 'package:one_org_staff/l10n/generated/app_localizations.dart';
import 'package:one_org_staff/shared/api_client.dart';

/// The staff chat and absence endpoints, as docs/staff/chat.md and
/// absence-reports.md describe them.
class _Server {
  _Server({this.old = false});

  /// Without the absence endpoints.
  final bool old;
  bool failNext = false;
  int readUpTo = 0;
  bool muted = false;
  bool seen = false;
  final clientIds = <String>[];

  /// How often a photo was asked for.
  int photoLoads = 0;
  late final messages = [
    _message(1, 'Assalomu alaykum', parent: true),
    _message(2, 'Vaalaykum assalom', parent: false),
    _message(3, 'Ertaga kechikamiz', parent: true),
  ];

  static Map<String, dynamic> _message(
    int id,
    String body, {
    required bool parent,
    String? clientId,
  }) => {
    'id': id,
    'client_id': clientId ?? 'c$id',
    'mine': !parent,
    'sender_side': parent ? 'parent' : 'teacher',
    'sender_name': parent ? 'Olim Valiyev' : 'Nodira Saidova',
    'sender_relation': parent ? 'father' : null,
    'body': body,
    'created_at': DateTime.now().toUtc().toIso8601String(),
  };

  int get unread =>
      messages.where((m) => m['mine'] != true && m['id'] > readUpTo).length;

  http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: {'content-type': 'application/json'},
  );

  ApiClient get api => ApiClient(
    baseUrl: 'https://school.test',
    readToken: () async => 'token',
    client: MockClient((request) async {
      final path = request.url.path;
      final q = request.url.queryParameters;
      if (path == '/chat/threads/100/photos') {
        if (failNext) {
          failNext = false;
          return _json({'message': 'Server is down.'}, 500);
        }
        final form = latin1.decode(request.bodyBytes);
        final id = RegExp(
          r'name="client_id"\s+([0-9a-f-]{36})',
        ).firstMatch(form)![1]!;
        expect(form, contains('filename="photo.jpg"'));
        clientIds.add(id);
        messages.add({
          ..._message(messages.length + 1, '', parent: false, clientId: id),
          'has_photo': true,
        });
        return _json({'ok': true, 'result': messages.last}, 201);
      }
      if (path.startsWith('/chat/threads/100/photos/')) {
        photoLoads++;
        return http.Response.bytes(_png, 200);
      }
      final body = request.body.isEmpty ? const {} : jsonDecode(request.body);
      if (path == '/chat/unread-count') {
        return _json({'ok': true, 'unread_count': unread});
      }
      if (path == '/chat/threads') {
        return _json({
          'ok': true,
          'result': [
            {
              'person_id': 100,
              'full_name': 'Valiyev Ali Olimovich',
              'picture': null,
              'unread_count': unread,
              'muted': muted,
              'last_message': messages.last,
            },
            {
              'person_id': 101,
              'full_name': 'Yusupova Samira',
              'picture': null,
              'unread_count': 0,
              'muted': false,
              'last_message': null,
            },
          ],
        });
      }
      if (path == '/chat/threads/100/read') {
        readUpTo = body['last_message_id'];
        return _json({'ok': true});
      }
      if (path == '/chat/threads/100/mute') {
        muted = body['muted'];
        return _json({'ok': true});
      }
      if (path == '/chat/threads/100/messages') {
        if (request.method == 'POST') {
          clientIds.add(body['client_id']);
          if (failNext) {
            failNext = false;
            return _json({'message': 'Server is down.'}, 500);
          }
          messages.add(
            _message(
              messages.length + 1,
              body['body'],
              parent: false,
              clientId: body['client_id'],
            ),
          );
          return _json({'ok': true, 'result': messages.last}, 201);
        }
        final after = int.tryParse(q['after_id'] ?? '') ?? 0;
        return _json({
          'ok': true,
          'meta': {'has_more': false, 'seen_message_id': 2},
          'result': [
            for (final m in messages)
              if (m['id'] > after) m,
          ],
        });
      }
      if (!old && path == '/absence-reports') {
        final today = isoDay(DateTime.now());
        return _json({
          'ok': true,
          'result': [
            {
              'id': 7,
              'person_id': 100,
              'full_name': 'Valiyev Ali Olimovich',
              'picture': null,
              'class_name': '7A',
              'start_date': today,
              'end_date': today,
              'reason': 'sick',
              'note': 'Isitmasi bor, shifokor uch kun uyda boʻlishni aytdi.',
              'reporter_name': 'Olim Valiyev',
              'reporter_relation': 'father',
              'created_at': '${today}T04:00:00.000Z',
              'seen_at': seen ? '${today}T05:00:00.000Z' : null,
              'seen_by_name': seen ? 'Nodira Saidova' : null,
              'can_confirm': true,
            },
          ],
        });
      }
      if (path == '/guardians' && q['person_id'] == '100') {
        return _json({
          'ok': true,
          'result': [
            {
              'id': 1,
              'full_name': 'Nargiza Valiyeva',
              'relation': 'mother',
              'phone': '+998901112233',
            },
          ],
        });
      }
      if (!old && path == '/absence-reports/7/confirm') {
        seen = true;
        return _json({'ok': true});
      }
      return _json({'message': 'Cannot ${request.method} $path'}, 404);
    }),
  );
}

/// Hands over [photos] instead of opening the phone's gallery or camera.
class _Picker extends ImagePickerPlatform {
  _Picker(this.photos);
  final List<Uint8List> photos;

  @override
  Future<List<XFile>> getMultiImageWithOptions({
    MultiImagePickerOptions options = const MultiImagePickerOptions(),
  }) async => [for (final p in photos) XFile.fromData(p)];

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async => XFile.fromData(photos.first);
}

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  Future<void> start(
    WidgetTester tester,
    _Server server, [
    String lang = 'en',
  ]) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(lang),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: ListView(children: [ParentsBar(api: server.api)]),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 31));
  }

  testWidgets('the class teacher reads, answers and retries', (tester) async {
    final server = _Server();
    await start(tester, server);
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.text('Chats with parents'));
    await tester.pumpAndSettle();
    expect(find.text('Ertaga kechikamiz'), findsOneWidget);
    expect(find.text('No messages yet'), findsOneWidget);

    await tester.tap(find.text('Valiyev Ali Olimovich'));
    await tester.pumpAndSettle();
    expect(find.text('Olim Valiyev · father'), findsWidgets);
    expect(server.readUpTo, 3);

    server.failNext = true;
    await tester.enterText(find.byType(TextField), 'Xoʻp');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Server is down. Tap to send again.'), findsOneWidget);

    await tester.tap(find.text('Xoʻp'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Server is down'), findsNothing);
    expect(find.text('Xoʻp'), findsOneWidget);
    // The same message, not a second one.
    expect(server.clientIds.toSet(), hasLength(1));

    // The parent answers; the open chat picks it up.
    server.messages.add(_Server._message(5, 'Rahmat', parent: true));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.text('Rahmat'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.notifications_none_rounded));
    await tester.pumpAndSettle();
    expect(server.muted, isTrue);
    await leave(tester);
  });

  test('emojis go in at the cursor and come out whole', () {
    final c = TextEditingController(text: 'Salom!');
    insertEmoji(c, '❤️', 2000); // never focused: at the end
    expect(c.text, 'Salom!❤️');
    c.selection = const TextSelection.collapsed(offset: 5);
    insertEmoji(c, '😊', 2000);
    expect(c.text, 'Salom😊!❤️');
    expect(c.selection.baseOffset, 7);
    eraseBack(c);
    expect(c.text, 'Salom!❤️');
    c.selection = TextSelection.collapsed(offset: c.text.length);
    eraseBack(c);
    expect(c.text, 'Salom!');
    c.selection = const TextSelection(baseOffset: 0, extentOffset: 6);
    eraseBack(c);
    eraseBack(c); // nothing left
    expect(c.text, '');
    insertEmoji(c, '😊', 1); // no room
    expect(c.text, '');
  });

  testWidgets('emojis and photos', (tester) async {
    final server = _Server();
    server.messages.add({
      ..._Server._message(4, '', parent: true),
      'has_photo': true,
    });
    await start(tester, server);
    await tester.tap(find.text('Chats with parents'));
    await tester.pumpAndSettle();
    expect(find.text('📷 Photo'), findsOneWidget);
    await tester.tap(find.text('Valiyev Ali Olimovich'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatPhoto), findsOneWidget);
    expect(server.photoLoads, 1);

    // The panel takes the keyboard's place, and the other way round.
    await tester.tap(find.byTooltip('Emojis'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('👍'));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '👍',
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.byType(EmojiPanel), findsNothing);
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(server.messages.last['body'], '👍');

    // Two photos: seen first, and only then sent, in order.
    ImagePickerPlatform.instance = _Picker([_png, _png]);
    await tester.tap(find.byTooltip('Photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();
    expect(server.messages, hasLength(5));
    server.failNext = true;
    await tester.tap(find.text('Send (2)'));
    await tester.pumpAndSettle();
    expect(server.messages, hasLength(6));
    expect(find.text('Server is down. Tap to send again.'), findsOneWidget);
    // The newest is the first: the list is drawn from the bottom up.
    await tester.tap(find.byType(ChatPhoto).first);
    await tester.pumpAndSettle();
    expect(server.messages, hasLength(7));
    expect(find.textContaining('Server is down'), findsNothing);
    // What was sent from here isn't loaded again.
    expect(server.photoLoads, 1);

    // A tap opens it.
    await tester.tap(find.byType(ChatPhoto).last);
    await tester.pumpAndSettle();
    expect(find.byType(InteractiveViewer), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();

    // Changing one's mind sends nothing.
    await tester.tap(find.byTooltip('Photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take a photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(server.messages, hasLength(7));
    await leave(tester);
  });

  testWidgets('an absence is marked as seen', (tester) async {
    final server = _Server();
    await start(tester, server);
    await tester.tap(find.text('Absences from parents'));
    await tester.pumpAndSettle();
    expect(find.text('Illness'), findsOneWidget);
    await tester.tap(find.text('Mark as seen'));
    await tester.pumpAndSettle();
    expect(find.text('Seen by Nodira Saidova'), findsOneWidget);
    expect(find.text('Mark as seen'), findsNothing);
    await leave(tester);
  });

  for (final lang in ['uz', 'ru', 'en']) {
    testWidgets('an absence opens with its details ($lang)', (tester) async {
      final l = lookupAppLocalizations(Locale(lang));
      final server = _Server();
      await start(tester, server, lang);
      await tester.tap(find.text(l.absenceReports));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Valiyev Ali Olimovich'));
      await tester.pumpAndSettle();
      expect(find.text('Olim Valiyev · ${l.chatFather}'), findsOneWidget);
      expect(find.text(l.absenceNotSeen), findsOneWidget);
      expect(find.text('+998901112233'), findsOneWidget);

      await tester.ensureVisible(find.text(l.absenceChat));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.absenceConfirm).last);
      await tester.pumpAndSettle();
      expect(server.seen, isTrue);

      await tester.tap(find.text('Valiyev Ali Olimovich'));
      await tester.pumpAndSettle();
      expect(find.text(l.absenceNotSeen), findsNothing);
      await tester.ensureVisible(find.text(l.absenceChat));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.absenceChat));
      await tester.pumpAndSettle();
      expect(find.text('Ertaga kechikamiz'), findsOneWidget);
      await leave(tester);
    });
  }

  testWidgets('an older server: only what it has', (tester) async {
    await start(tester, _Server(old: true));
    expect(find.text('Chats with parents'), findsOneWidget);
    expect(find.text('Absences from parents'), findsNothing);
    await leave(tester);
  });

  for (final lang in ['uz', 'ru', 'en']) {
    testWidgets('fits a small phone ($lang)', (tester) async {
      final l = lookupAppLocalizations(Locale(lang));
      await start(tester, _Server(), lang);
      for (final page in [l.parentsChats, l.absenceReports]) {
        await tester.tap(find.text(page));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
      }
      await leave(tester);
    });
  }
}
