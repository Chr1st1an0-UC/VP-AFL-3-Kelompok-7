import 'package:flutter/foundation.dart';

import '../Model/claimed_reward_data.dart';
import '../Model/destination.dart';
import '../Model/pending_reward.dart';
import '../Model/running_expedition.dart';

abstract class ExpeditionRepository implements Listenable {
  Future<void> load();

  List<Destination> get destinations;
  List<RunningExpedition> get runningExpeditions;
  List<PendingReward> get pendingRewards;
  int get totalClaimedCount;

  Destination? findDestinationById(String destinationId);
  RunningExpedition? runningExpeditionFor(String petId);
  PendingReward? findPendingRewardById(String rewardId);

  bool isOnExpedition(String petId);
  int? endHourOf(String petId);

  Future<List<Destination>> fetchDestinations();

  Future<void> startExpedition(RunningExpedition expedition);

  Future<List<PendingReward>> completeExpeditionsAtHour(
    int hour, {
    required String? Function(String petId) petNameLookup,
  });

  Future<ClaimedRewardData> claimRewardFromServer(String destinationId);

  Future<PendingReward?> removePendingReward(
    String rewardId, {
    bool incrementClaimed = true,
  });
}
