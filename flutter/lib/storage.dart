import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'game.dart';

class GameStore {
  GameStore(this.prefs, {this.namespace = ''});
  final String namespace;
  final SharedPreferences prefs;
  Future<void> _writes = Future.value();
  String? error;
  Map<String, dynamic> read(String key) {
    try {
      final raw = prefs.getString(namespace + key);
      return raw == null
          ? {}
          : (jsonDecode(raw) as Map).cast<String, dynamic>();
    } catch (_) {
      return {};
    }
  }

  Game? load(String mode) {
    try {
      final data = read('game.$mode');
      return data.isEmpty ? null : Game.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  Future<void> write(String key, Map<String, dynamic> value) {
    final encoded = jsonEncode(value);
    _writes = _writes.then((_) async {
      try {
        if (!await prefs.setString(namespace + key, encoded)) {
          error = 'Could not save. Keep the app open and try again.';
        }
      } catch (_) {
        error = 'Storage unavailable. Progress may not be saved.';
      }
    });
    return _writes;
  }

  Future<void> save(String mode, Game game) =>
      write('game.$mode', game.toJson());
  Future<void> flush() => _writes;
  Future<void> clearAccount() async {
    if (namespace.isEmpty) throw StateError('Account namespace required');
    await flush();
    for (final key
        in prefs.getKeys().where((k) => k.startsWith(namespace)).toList()) {
      if (!await prefs.remove(key)) throw StateError('Local deletion failed');
    }
  }
}
