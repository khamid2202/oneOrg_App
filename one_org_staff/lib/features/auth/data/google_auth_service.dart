import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

import '../domain/auth_repository.dart';

/// The OAuth client IDs Google sign-in needs. Not secrets: they ship inside
/// every build. `--dart-define=GOOGLE_SERVER_CLIENT_ID=…` (and
/// `GOOGLE_IOS_CLIENT_ID`) win over the defaults below.
///
/// - **Server** is a web client ID. Google makes the ID token out to it, so
///   the backend's `GOOGLE_CLIENT_ID` (a comma list) must include it. Android
///   needs only this, plus Android OAuth clients for `com.oneorg.staff` with
///   the signing SHA-1s in the same Google Cloud project (Firebase made them
///   from the fingerprints on the app).
/// - **iOS** is an iOS OAuth client for bundle `com.oneorg.staff`. Its
///   reversed form must also be a URL scheme in `ios/Runner/Info.plist`
///   (`CFBundleURLTypes`), or Google's SDK stops the app on the first tap.
class GoogleSignInConfig {
  const GoogleSignInConfig({required this.serverClientId, this.iosClientId});

  /// The web client Firebase made for dombit-international-school (in
  /// `google-services.json`). The backend's `GOOGLE_CLIENT_ID` must list it.
  static const _serverDefault =
      '612370542927-4haeman2cvcjps7u3ofar6f6hcs7aiqg.apps.googleusercontent.com';
  static const _iosDefault = '';

  factory GoogleSignInConfig.fromEnvironment() => const GoogleSignInConfig(
    serverClientId: String.fromEnvironment(
      'GOOGLE_SERVER_CLIENT_ID',
      defaultValue: _serverDefault,
    ),
    iosClientId: String.fromEnvironment(
      'GOOGLE_IOS_CLIENT_ID',
      defaultValue: _iosDefault,
    ),
  );

  final String serverClientId;
  final String? iosClientId;

  /// Whether this platform has what it needs; the buttons hide otherwise.
  bool isConfiguredFor(TargetPlatform platform) {
    if (serverClientId.trim().isEmpty) return false;
    return switch (platform) {
      TargetPlatform.android => true,
      TargetPlatform.iOS => (iosClientId ?? '').trim().isNotEmpty,
      _ => false,
    };
  }
}

/// The user closed Google's account picker: not an error to show.
class GoogleCancelled implements Exception {}

/// The Google account isn't linked to any OneOrg account (and its email
/// doesn't match exactly one), so the server refused it.
class GoogleNotLinked implements Exception {}

/// Asks Google for an ID token. Swapped out in tests.
typedef GoogleIdTokenSource = Future<String> Function();

/// Google sign-in and linking, on the web's endpoints:
/// `POST /auth/google` signs in; `/auth/account/google` links and unlinks.
class GoogleAuthService {
  GoogleAuthService({
    required http.Client client,
    required String baseUrl,
    GoogleSignInConfig? config,
    GoogleIdTokenSource? idToken,
  }) : _client = client,
       _baseUrl = baseUrl.endsWith('/')
           ? baseUrl.substring(0, baseUrl.length - 1)
           : baseUrl,
       _idToken = idToken ?? _PluginTokens(config!).idToken;

  final http.Client _client;
  final String _baseUrl;
  final GoogleIdTokenSource _idToken;

  static const _json = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  Map<String, String> _auth(String token) => {
    ..._json,
    'Authorization': 'Bearer $token',
  };

  /// Picks a Google account and signs in with it. Returns the session token,
  /// like the password sign-in.
  Future<String> signIn() async {
    final credential = await _idToken();
    final r = await _client.post(
      Uri.parse('$_baseUrl/auth/google'),
      headers: _json,
      body: jsonEncode({'credential': credential, 'uses_bearer_token': true}),
    );
    if (r.statusCode == 401) throw GoogleNotLinked();
    final body = _decode(r, 'Unable to sign in with Google right now.');
    final token = (body['user'] as Map?)?['token'];
    if (token is! String || token.isEmpty) {
      throw const AuthFailure('Unable to sign in with Google right now.');
    }
    return token;
  }

  /// The Google account linked to the signed-in user, or null.
  Future<LinkedGoogle?> linked(String token) async {
    final r = await _client.get(
      Uri.parse('$_baseUrl/auth/account/sign-in-methods'),
      headers: _auth(token),
    );
    final result = _decode(r, 'Unable to load sign-in methods.')['result'];
    final google = result is Map ? result['google'] : null;
    if (google is! Map || google['linked'] != true) return null;
    return LinkedGoogle(email: (google['email'] as String?)?.trim());
  }

  /// Picks a Google account and links it to the signed-in user.
  Future<void> link(String token) async {
    final credential = await _idToken();
    final r = await _client.post(
      Uri.parse('$_baseUrl/auth/account/google'),
      headers: _auth(token),
      body: jsonEncode({'credential': credential}),
    );
    _decode(r, 'Unable to link Google right now.');
  }

  Future<void> unlink(String token) async {
    final r = await _client.delete(
      Uri.parse('$_baseUrl/auth/account/google'),
      headers: _auth(token),
    );
    _decode(r, 'Unable to remove Google right now.');
  }

  /// The JSON body of a 2xx, or an [AuthFailure] with the server's message.
  static Map<String, dynamic> _decode(http.Response r, String fallback) {
    Object? decoded;
    try {
      decoded = r.body.isEmpty ? null : jsonDecode(r.body);
    } catch (_) {
      decoded = null;
    }
    final body = decoded is Map ? decoded.cast<String, dynamic>() : const {};
    if (r.statusCode < 200 || r.statusCode >= 300) {
      final message = body['message'];
      throw AuthFailure(
        message is String && message.trim().isNotEmpty
            ? message.trim()
            : fallback,
      );
    }
    return body.cast<String, dynamic>();
  }
}

class LinkedGoogle {
  const LinkedGoogle({this.email});

  final String? email;
}

/// The real account picker (`google_sign_in`).
class _PluginTokens {
  _PluginTokens(this._config);

  final GoogleSignInConfig _config;
  Future<void>? _ready;

  Future<String> idToken() async {
    final google = GoogleSignIn.instance;
    _ready ??= google.initialize(
      clientId: defaultTargetPlatform == TargetPlatform.iOS
          ? _config.iosClientId
          : null,
      serverClientId: _config.serverClientId,
    );
    await _ready;
    try {
      final account = await google.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw const AuthFailure('Google did not return a sign-in token.');
      }
      return token;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw GoogleCancelled();
      }
      rethrow;
    } finally {
      // Ask for the account each time; a shared phone shouldn't remember it.
      await google.signOut().catchError((_) {});
    }
  }
}
