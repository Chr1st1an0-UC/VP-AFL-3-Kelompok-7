import 'package:flutter/material.dart';

import '../ViewModel/achievement_view_model.dart';
import '../Widget/achievement_banner.dart';

class AchievementScreen extends StatefulWidget {
  const AchievementScreen({
    super.key,
    required this.viewModel,
  });

  final AchievementViewModel viewModel;

  @override
  State<AchievementScreen> createState() => _AchievementScreenState();
}

class _AchievementScreenState extends State<AchievementScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.init();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Pencapaian'),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Chip(
                  label: Text('${vm.unlockedCount}/${vm.totalCount}'),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (vm.hasBanner) ...[
                AchievementBanner(viewModel: vm),
                const SizedBox(height: 16),
              ],
              for (final achievement in vm.achievements)
                Card(
                  color: achievement.isUnlocked
                      ? colorScheme.secondaryContainer.withValues(alpha: 0.45)
                      : null,
                  child: ListTile(
                    leading: Icon(
                      achievement.isUnlocked
                          ? Icons.emoji_events
                          : Icons.lock_outline,
                      color: achievement.isUnlocked
                          ? colorScheme.primary
                          : colorScheme.outline,
                    ),
                    title: Text(
                      achievement.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: achievement.isUnlocked
                            ? null
                            : colorScheme.onSurfaceVariant,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(achievement.description),
                        const SizedBox(height: 4),
                        Text(
                          achievement.isUnlocked
                              ? 'Terbuka pada jam ${achievement.unlockedHour ?? 0}'
                              : 'Terkunci',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: achievement.isUnlocked
                                        ? colorScheme.primary
                                        : colorScheme.outline,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ],
                    ),
                    trailing: Chip(
                      label: Text('+${achievement.rewardCoins} koin'),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
