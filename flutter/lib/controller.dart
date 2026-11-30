import 'package:flutter/foundation.dart';

import 'game.dart';
import 'storage.dart';
import 'monetization.dart';

class AppController extends ChangeNotifier {
  AppController(this.store, {this.ads, this.purchases}) {
    settings = store.read('settings');
    stats = store.read('stats');
    select('classic');
  }
  final GameStore store;
  final Ads? ads;
  final Purchases? purchases;
  late Map<String, dynamic> settings, stats;
  late Game game;
  String mode = 'classic';
  int undos = 3;
  bool paused = false;
  bool get sound => settings['sound'] != false;
  bool get haptics => settings['haptics'] != false;
  String get theme => settings['theme'] as String? ?? 'dark';
  late String saveKey;
  final Map<String, Game> sessions = {};
  final Map<String, int> undoSessions = {};
  static const modes = {
    'classic': 4,
    'mini': 3,
    'advanced': 5,
    'expert': 6,
    'daily': 4,
  };

  void select(String value) {
    if (sessions.isNotEmpty) {
      sessions[saveKey] = game;
      undoSessions[saveKey] = undos;
    }
    mode = value;
    saveKey = mode == 'daily' ? 'daily.${dailyKey(DateTime.now())}' : mode;
    final data = store.read('session.$saveKey');
    undos = undoSessions[saveKey] ?? (data['undos'] as int?) ?? 3;
    game =
        sessions[saveKey] ??
        store.load(saveKey) ??
        Game(
          size: modes[value]!,
          seed: value == 'daily' ? dailySeed(dailyKey(DateTime.now())) : null,
        );
    game.best = (stats['best.$mode'] as int?) ?? game.best;
    sessions[saveKey] = game;
    paused = false;
    notifyListeners();
  }

  Future<void> persist() {
    store.save(saveKey, game);
    store.write('session.$saveKey', {'undos': undos});
    return store.write('stats', stats);
  }

  bool move(Direction direction) {
    if (paused || game.over) return false;
    if (!game.move(direction)) return false;
    stats['moves'] = ((stats['moves'] as int?) ?? 0) + 1;
    final best = (stats['best.$mode'] as int?) ?? 0;
    if (game.score > best) stats['best.$mode'] = game.score;
    final largest = game.board.reduce((a, b) => a > b ? a : b);
    if (largest > ((stats['largest'] as int?) ?? 0)) stats['largest'] = largest;
    if (game.over) finish();
    persist();
    notifyListeners();
    return true;
  }

  void finish() {
    if (!game.completionCounted) {
      game.completionCounted = true;
      stats['completed'] = ((stats['completed'] as int?) ?? 0) + 1;
    }
  }

  void undo() {
    if (undos > 0 && game.undo()) {
      undos--;
      persist();
      notifyListeners();
    }
  }

  void rewardUndo() {
    undos++;
    persist();
    notifyListeners();
  }

  void rewardSecondChance() {
    if (game.secondChance()) {
      persist();
      notifyListeners();
    }
  }

  void restart() {
    if (mode == 'daily') {
      game = Game(seed: dailySeed(saveKey.substring(6)));
    } else {
      game.restart();
    }
    game.best = (stats['best.$mode'] as int?) ?? game.best;
    undos = 3;
    stats['started'] = ((stats['started'] as int?) ?? 0) + 1;
    persist();
    notifyListeners();
  }

  void setOption(String key, dynamic value) {
    settings[key] = value;
    store.write('settings', settings);
    notifyListeners();
  }

  void celebrate() {
    game.celebrated = true;
    persist();
  }
}
