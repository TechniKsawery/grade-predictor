import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'demo_data.dart';

/// Answers the HTTP requests of the Supabase client from data kept in the browser, so the
/// demo runs on the same code as the real app.
class DemoBackend {
  DemoBackend(this._prefs) {
    final saved = _prefs.getString(_storageKey);
    if (saved == null) {
      _db = demoTables(DateTime.now());
    } else {
      _db = (jsonDecode(saved) as Map<String, dynamic>).map(
        (table, rows) => MapEntry(table, (rows as List).cast<Map<String, dynamic>>()),
      );
    }
  }

  static const String url = 'https://demo.invalid';
  static const String email = 'demo@gradepredictor.app';
  static const String password = 'demo1234';
  static const String _storageKey = 'grade-predictor-demo';

  final SharedPreferences _prefs;
  late Map<String, List<Map<String, dynamic>>> _db;
  int _nextId = DateTime.now().microsecondsSinceEpoch;

  late final http.Client client = MockClient(_handle);

  Future<void> reset() async {
    _db = demoTables(DateTime.now());
    await _prefs.remove(_storageKey);
  }

  Future<void> _save() => _prefs.setString(_storageKey, jsonEncode(_db));

  Future<http.Response> _handle(http.Request request) async {
    final path = request.url.pathSegments;
    final response = switch (path.first) {
      'auth' => await _auth(path.last, request),
      'rest' => await _rest(path.last, request),
      _ => _json({'message': 'Not available in the demo'}, 404),
    };
    return http.Response.bytes(response.bodyBytes, response.statusCode, headers: response.headers, request: request);
  }

  static http.Response _json(Object? body, [int status = 200]) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json; charset=utf-8'});

  // --- Accounts ---

  Future<http.Response> _auth(String action, http.Request request) async {
    final body = request.body.isEmpty ? const <String, dynamic>{} : jsonDecode(request.body) as Map<String, dynamic>;
    final users = _db['users']!;
    final byEmail = users.where((u) => u['email'] == body['email']).firstOrNull;

    switch (action) {
      case 'token':
        if (request.url.queryParameters['grant_type'] == 'refresh_token') {
          final user = users.where((u) => u['id'] == body['refresh_token']).firstOrNull;
          if (user != null) return _json(_session(user));
        } else if (byEmail != null && (byEmail['email'] != email || body['password'] == password)) {
          // Passwords are not stored, so accounts created in the demo accept any
          return _json(_session(byEmail));
        }
        return _json({'code': 'invalid_credentials', 'message': 'Invalid login credentials'}, 400);
      case 'signup':
        if (byEmail != null) return _json({'code': 'user_already_exists', 'message': 'User already registered'}, 422);
        final user = {'id': _newId(), 'email': body['email']};
        final name = (body['data'] as Map?)?['display_name'] ?? (body['email'] as String).split('@').first;
        users.add(user);
        _db['profiles']!.add({'id': user['id'], 'display_name': name, 'avatar_url': null});
        await _save();
        return _json(_session(user));
      case 'user':
        final user = users.firstWhere((u) => u['id'] == _userId(request));
        if (body['email'] != null) {
          user['email'] = body['email'];
          await _save();
        }
        return _json(_user(user));
      default:
        return http.Response('', 204);
    }
  }

  Map<String, dynamic> _user(Map<String, dynamic> user) => {
    ...user,
    'aud': 'authenticated',
    'created_at': '2026-01-01T00:00:00Z',
    'app_metadata': <String, dynamic>{},
    'user_metadata': <String, dynamic>{},
  };

  Map<String, dynamic> _session(Map<String, dynamic> user) {
    String part(Object value) => base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    const expiresAt = 4102444800; // the year 2100
    return {
      'access_token': '${part({'alg': 'none'})}.${part({'sub': user['id'], 'exp': expiresAt})}.demo',
      'token_type': 'bearer',
      'expires_in': expiresAt - DateTime.now().millisecondsSinceEpoch ~/ 1000,
      'expires_at': expiresAt,
      'refresh_token': user['id'],
      'user': _user(user),
    };
  }

  String? _userId(http.Request request) {
    final token = (request.headers['Authorization'] ?? '').split('.');
    if (token.length != 3) return null;
    return (jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(token[1])))) as Map)['sub'] as String?;
  }

  // --- Tables ---

  /// The same rule as the RLS policies: every user sees only their own rows.
  bool _isOwn(String table, Map<String, dynamic> row, String? userId) => switch (table) {
    'profiles' => row['id'] == userId,
    'subjects' => row['user_id'] == userId,
    _ => _db['subjects']!.any((s) => s['id'] == row['subject_id'] && s['user_id'] == userId),
  };

  Future<http.Response> _rest(String table, http.Request request) async {
    final rows = _db[table];
    if (rows == null) return _json({'message': 'Unknown table'}, 404);
    final userId = _userId(request);
    final query = request.url.queryParameters;
    final filters = query.entries.where((e) => e.value.startsWith('eq.'));
    var result = rows
        .where((row) => _isOwn(table, row, userId))
        .where((row) => filters.every((f) => '${row[f.key]}' == f.value.substring(3)))
        .toList();

    switch (request.method) {
      case 'POST':
        final row = {
          'id': _newId(),
          'created_at': DateTime.now().toIso8601String(),
          ...jsonDecode(request.body) as Map<String, dynamic>,
        };
        if (!_isOwn(table, row, userId)) return _json({'code': '42501', 'message': 'Row-level security'}, 403);
        rows.add(row);
        result = [row];
        await _save();
      case 'PATCH':
        for (final row in result) {
          row.addAll(jsonDecode(request.body) as Map<String, dynamic>);
        }
        await _save();
      case 'DELETE':
        final ids = result.map((row) => row['id']).toSet();
        rows.removeWhere((row) => ids.contains(row['id']));
        if (table == 'subjects') {
          for (final child in ['grades', 'exams']) {
            _db[child]!.removeWhere((row) => ids.contains(row['subject_id']));
          }
        }
        await _save();
    }

    final order = query['order']?.split('.');
    if (order != null) {
      final direction = order[1] == 'desc' ? -1 : 1;
      result.sort((a, b) => direction * '${a[order[0]]}'.compareTo('${b[order[0]]}'));
    }
    if (request.headers['Accept'] == 'application/vnd.pgrst.object+json') {
      if (result.length != 1) return _json({'code': 'PGRST116', 'message': 'Not a single row', 'details': '${result.length} rows'}, 406);
      return _json(result.single);
    }
    return _json(result);
  }

  String _newId() => 'demo-${_nextId++}';
}
