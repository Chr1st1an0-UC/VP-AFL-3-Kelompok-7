import 'dart:math';

class ExpeditionService {
  ExpeditionService({this.failureRate = 0.1, Random? random})
      : _random = random ?? Random();

  final double failureRate;
  final Random _random;

  static const List<Map<String, dynamic>> _destinations = [
    {
      'id': 'taman',
      'name': 'Taman Kota',
      'durationHours': 4,
      'minEnergy': 40,
      'energyCost': 30,
      'minStage': 'remaja',
      'minCoins': 10,
      'maxCoins': 25,
    },
    {
      'id': 'hutan',
      'name': 'Hutan Bambu',
      'durationHours': 8,
      'minEnergy': 60,
      'energyCost': 50,
      'minStage': 'dewasa',
      'minCoins': 30,
      'maxCoins': 60,
    },
  ];

  Future<List<Map<String, dynamic>>> fetchDestinations() async {
    await Future.delayed(const Duration(seconds: 1));
    if (_random.nextDouble() < failureRate) {
      throw Exception('expedition_unavailable');
    }
    return _destinations
        .map((entry) => Map<String, dynamic>.from(entry))
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> claimReward(String destinationId) async {
    await Future.delayed(const Duration(seconds: 1));
    if (_random.nextDouble() < failureRate) {
      throw Exception('reward_failed');
    }

    Map<String, dynamic>? destination;
    for (final entry in _destinations) {
      if (entry['id'] == destinationId) {
        destination = entry;
        break;
      }
    }
    if (destination == null) {
      throw Exception('reward_failed');
    }

    final minCoins = destination['minCoins'] as int;
    final maxCoins = destination['maxCoins'] as int;
    final coins = minCoins + _random.nextInt(maxCoins - minCoins + 1);

    String? itemId;
    final roll = _random.nextDouble();
    if (destinationId == 'taman') {
      if (roll < 0.30) {
        itemId = 'biskuit';
      }
    } else if (destinationId == 'hutan') {
      if (roll < 0.10) {
        itemId = 'obat';
      } else if (roll < 0.50) {
        itemId = 'ikan';
      }
    }

    return {
      'coins': coins,
      'itemId': itemId,
    };
  }
}
