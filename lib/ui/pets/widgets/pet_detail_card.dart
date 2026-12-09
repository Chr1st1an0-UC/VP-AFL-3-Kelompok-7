import 'package:flutter/material.dart';

import '../pet_view_model.dart';
import 'stat_bar.dart';

/// Kartu detail pet aktif: nama, tahap, umur, CP, status, aktivitas, dan stat bars (UI-02).
class PetDetailCard extends StatelessWidget {
  const PetDetailCard({
    super.key,
    required this.pet,
    required this.hasBall,
  });

  final PetUiModel pet;
  final bool hasBall;

  @override
  Widget build(BuildContext context) {
    final statusLabel = _statusLabel(pet.status);
    final statusColor = _statusColor(pet.status);
    final stageLabel = _stageLabel(pet.stage);
    final activityText = pet.onExpedition
        ? 'Sedang ekspedisi sampai Jam ${pet.expeditionEndHour ?? '-'}'
        : 'Di rumah';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    pet.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                Chip(
                  label: Text(statusLabel),
                  backgroundColor: statusColor.withAlpha(38),
                  labelStyle: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                Text('Tahap: $stageLabel'),
                Text('Umur: ${pet.age} jam'),
                Text('CP: ${pet.carePoints}'),
                if (hasBall) const Text('Bonus Bola: +25 Senang'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  pet.onExpedition ? Icons.explore : Icons.home,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text('Aktivitas: $activityText'),
              ],
            ),
            const Divider(height: 24),
            StatBar(
              label: 'Lapar (Hunger)',
              value: pet.hunger,
              color: pet.hunger >= 80
                  ? Colors.red
                  : (pet.hunger >= 50 ? Colors.orange : Colors.teal),
            ),
            const SizedBox(height: 10),
            StatBar(
              label: 'Senang (Happiness)',
              value: pet.happiness,
              color: pet.happiness <= 10 ? Colors.red : Colors.amber.shade700,
            ),
            const SizedBox(height: 10),
            StatBar(
              label: 'Energi (Energy)',
              value: pet.energy,
              color: pet.energy <= 20 ? Colors.red : Colors.green,
            ),
          ],
        ),
      ),
    );
  }

  static String _statusLabel(PetHealthStatus status) => switch (status) {
        PetHealthStatus.sakit => 'Sakit',
        PetHealthStatus.lapar => 'Lapar',
        PetHealthStatus.lelah => 'Lelah',
        PetHealthStatus.sehat => 'Sehat',
      };

  static Color _statusColor(PetHealthStatus status) => switch (status) {
        PetHealthStatus.sakit => Colors.red,
        PetHealthStatus.lapar => Colors.orange.shade800,
        PetHealthStatus.lelah => Colors.blueGrey,
        PetHealthStatus.sehat => Colors.green.shade700,
      };

  static String _stageLabel(PetGrowthStage stage) => switch (stage) {
        PetGrowthStage.bayi => 'Bayi',
        PetGrowthStage.remaja => 'Remaja',
        PetGrowthStage.dewasa => 'Dewasa',
      };
}
