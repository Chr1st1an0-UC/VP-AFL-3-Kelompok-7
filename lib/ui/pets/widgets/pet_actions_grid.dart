import 'package:flutter/material.dart';

class PetActionsGrid extends StatelessWidget {
  const PetActionsGrid({
    super.key,
    required this.isBusy,
    required this.onFeed,
    required this.onPlay,
    required this.onSleep,
    required this.onSkipHour,
    required this.onAdopt,
  });

  final bool isBusy;
  final VoidCallback onFeed;
  final VoidCallback onPlay;
  final VoidCallback onSleep;
  final VoidCallback onSkipHour;
  final VoidCallback onAdopt;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: isBusy ? null : onFeed,
          icon: const Icon(Icons.restaurant),
          label: const Text('Feed'),
        ),
        FilledButton.icon(
          onPressed: isBusy ? null : onPlay,
          icon: const Icon(Icons.sports_esports),
          label: const Text('Play'),
        ),
        FilledButton.icon(
          onPressed: isBusy ? null : onSleep,
          icon: const Icon(Icons.bedtime),
          label: const Text('Sleep (+3j)'),
        ),
        OutlinedButton.icon(
          onPressed: isBusy ? null : onSkipHour,
          icon: const Icon(Icons.fast_forward),
          label: const Text('Skip 1 Hour'),
        ),
        OutlinedButton.icon(
          onPressed: isBusy ? null : onAdopt,
          icon: const Icon(Icons.add_circle_outline),
          label: const Text('Adopt'),
        ),
      ],
    );
  }
}
