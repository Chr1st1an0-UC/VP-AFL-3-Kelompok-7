import 'package:flutter/foundation.dart';
abstract class GameClockRepository implements Listenable {
  Future<void> load();
  int get hour;
  int get day;
  Future<int> advanceOneHour();
}