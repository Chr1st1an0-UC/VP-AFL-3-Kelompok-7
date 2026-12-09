import 'package:flutter/material.dart';

import '../ViewModel/achievement_view_model.dart';

class AchievementBanner extends StatelessWidget {
  const AchievementBanner({
    super.key,
    required this.viewModel,
  });

  final AchievementViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final banner = viewModel.latestUnlockedBanner;
        if (banner == null) {
          return const SizedBox.shrink();
        }

        final colorScheme = Theme.of(context).colorScheme;
        return Material(
          color: colorScheme.primaryContainer,
          elevation: 2,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  Icons.emoji_events,
                  color: colorScheme.onPrimaryContainer,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Pencapaian Terbuka!',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        '${banner.title} (+${banner.rewardCoins} koin)',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onPrimaryContainer,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: viewModel.dismissBanner,
                  icon: Icon(
                    Icons.close,
                    color: colorScheme.onPrimaryContainer,
                  ),
                  tooltip: 'Tutup',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
