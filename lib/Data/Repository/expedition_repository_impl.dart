import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../Domain/Model/claimed_reward_data.dart';
import '../../Domain/Model/destination.dart';
import '../../Domain/Model/pending_reward.dart';
import '../../Domain/Model/running_expedition.dart';
import '../../Domain/Repository/expedition_repository.dart';
import '../Service/expedition_service.dart';
import '../Service/storage_service.dart';

class ExpeditionRepositoryImpl extends ChangeNotifier
    implements ExpeditionRepository {
  ExpeditionRepositoryImpl({
    required this._expeditionService,
    required this._storageService,
  });

  static const String _storageKey = 'piaraku_expedition_v1';

  final ExpeditionService _expeditionService;
  final StorageService _storageService;

  List<Destination> _destinations = const [];
  List<RunningExpedition> _runningExpeditions = const [];
  List<PendingReward> _pendingRewards = const [];
  int _totalClaimedCount = 0;
  bool _loaded = false;

  @override
  List<Destination> get destinations => List.unmodifiable(_destinations);

  @override
  List<RunningExpedition> get runningExpeditions =>
      List.unmodifiable(_runningExpeditions);

  @override
  List<PendingReward> get pendingRewards => List.unmodifiable(_pendingRewards);

  @override
  int get totalClaimedCount => _totalClaimedCount;

  @override
  Destination? findDestinationById(String destinationId) {
    for (final destination in _destinations) {
      if (destination.id == destinationId) return destination;
    }
    return null;
  }

  @override
  RunningExpedition? runningExpeditionFor(String petId) {
    for (final expedition in _runningExpeditions) {
      if (expedition.petId == petId) return expedition;
    }
    return null;
  }

  @override
  PendingReward? findPendingRewardById(String rewardId) {
    for (final reward in _pendingRewards) {
      if (reward.id == rewardId) return reward;
    }
    return null;
  }

  @override
  bool isOnExpedition(String petId) => runningExpeditionFor(petId) != null;

  @override
  int? endHourOf(String petId) => runningExpeditionFor(petId)?.endHour;

  @override
  Future<void> load() async {
    if (_loaded) return;
    final raw = await _storageService.read(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      final json = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final rawRunning = json['runningExpeditions'] as List<dynamic>? ?? const [];
      final rawPending = json['pendingRewards'] as List<dynamic>? ?? const [];

      _runningExpeditions = rawRunning
          .map(
            (e) => RunningExpedition.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
      _pendingRewards = rawPending
          .map(
            (e) => PendingReward.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
      _totalClaimedCount = (json['totalClaimedCount'] as num?)?.toInt() ?? 0;
    }
    _loaded = true;
    notifyListeners();
  }

  @override
  Future<List<Destination>> fetchDestinations() async {
    final rawList = await _expeditionService.fetchDestinations();
    _destinations = rawList
        .map(Destination.fromJson)
        .toList(growable: false);
    notifyListeners();
    return destinations;
  }

  @override
  Future<void> startExpedition(RunningExpedition expedition) async {
    await load();
    _runningExpeditions = [..._runningExpeditions, expedition];
    await _persist();
    notifyListeners();
  }

  @override
  Future<List<PendingReward>> completeExpeditionsAtHour(
    int hour, {
    required String? Function(String petId) petNameLookup,
  }) async {
    await load();

    final stillRunning = <RunningExpedition>[];
    final newlyCompleted = <PendingReward>[];

    for (final expedition in _runningExpeditions) {
      if (hour >= expedition.endHour) {
        final petName = petNameLookup(expedition.petId) ?? expedition.petId;
        newlyCompleted.add(
          PendingReward(
            id: expedition.id,
            petId: expedition.petId,
            petName: petName,
            destinationId: expedition.destinationId,
            destinationName: expedition.destinationName,
            completedHour: hour,
          ),
        );
      } else {
        stillRunning.add(expedition);
      }
    }

    if (newlyCompleted.isEmpty) {
      return const [];
    }

    _runningExpeditions = stillRunning;
    _pendingRewards = [..._pendingRewards, ...newlyCompleted];
    await _persist();
    notifyListeners();
    return List.unmodifiable(newlyCompleted);
  }

  @override
  Future<ClaimedRewardData> claimRewardFromServer(String destinationId) async {
    final raw = await _expeditionService.claimReward(destinationId);
    return ClaimedRewardData.fromJson(raw);
  }

  @override
  Future<PendingReward?> removePendingReward(
    String rewardId, {
    bool incrementClaimed = true,
  }) async {
    await load();
    final idx = _pendingRewards.indexWhere((r) => r.id == rewardId);
    if (idx < 0) return null;

    final removed = _pendingRewards[idx];
    final updated = List<PendingReward>.from(_pendingRewards)..removeAt(idx);
    _pendingRewards = updated;
    if (incrementClaimed) {
      _totalClaimedCount += 1;
    }

    await _persist();
    notifyListeners();
    return removed;
  }

  Future<void> _persist() async {
    final payload = {
      'runningExpeditions':
          _runningExpeditions.map((e) => e.toJson()).toList(growable: false),
      'pendingRewards':
          _pendingRewards.map((e) => e.toJson()).toList(growable: false),
      'totalClaimedCount': _totalClaimedCount,
    };
    await _storageService.write(_storageKey, jsonEncode(payload));
  }
}
