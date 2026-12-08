import 'package:flutter/material.dart';
class EmptyPetsView extends StatelessWidget {
  const EmptyPetsView({
    super.key,
    required this.isBusy,
    required this.onFreeAdopt,
    required this.onSkipHour,
  });

  final bool isBusy;
  final VoidCallback onFreeAdopt;
  final VoidCallback onSkipHour;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.pets_outlined, size: 64),
            const SizedBox(height: 12),
            Text(
              'Tidak ada peliharaan tersisa',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Kamu dapat mengadopsi peliharaan baru secara gratis. '
              'Koin dan inventory tetap tersimpan.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: isBusy ? null : onFreeAdopt,
              icon: const Icon(Icons.favorite),
              label: const Text('Adopsi Gratis'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: isBusy ? null : onSkipHour,
              icon: const Icon(Icons.fast_forward),
              label: const Text('Skip 1 Jam'),
            ),
          ],
        ),
      ),
    );
  }
}
