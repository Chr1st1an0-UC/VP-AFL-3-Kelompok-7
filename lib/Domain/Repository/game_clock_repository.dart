import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../game_rules.dart';
import '../../Model/Service/storage_service.dart';

abstract class GameClockRepository implements Listenable {
  Future<void> load();
  int get hour;
  int get day;
  Future<int> advanceOneHour();
}

class GameClockRepositoryImpl extends ChangeNotifier
    implements GameClockRepository {
  GameClockRepositoryImpl(this._storage);
  final StorageService _storage;

  static const _storageKey = 'clock_state';

  int _hour = GameRules.initialHour;

  @override
  int get hour => _hour;

  @override
  int get day => _hour ~/ GameRules.hoursPerDay + 1;

  @override
  Future<void> load() async {
    final raw = await _storage.read(_storageKey);
    if (raw != null) {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _hour = json['hour'] as int;
    }
    notifyListeners();
  }

  @override
  Future<int> advanceOneHour() async {
    _hour += 1;
    notifyListeners();
    await _storage.write(_storageKey, jsonEncode({'hour': _hour}));
    return _hour;
  }
}