import 'package:flutter/material.dart';

import 'pet_feedback_helper.dart';
import 'pet_view_model.dart';
import 'widgets/empty_pets_view.dart';
import 'widgets/pet_actions_grid.dart';
import 'widgets/pet_detail_card.dart';
import 'widgets/pet_selector.dart';


class PetScreen extends StatelessWidget {
  const PetScreen({super.key, required this.viewModel});

  final PetViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        showPendingPetFeedback(context, viewModel);

        final pets = viewModel.pets;
        final selected = viewModel.selectedPet;

        if (pets.isEmpty || selected == null) {
          return EmptyPetsView(
            isBusy: viewModel.isBusy,
            onFreeAdopt: () => _openAdoptDialog(context, isFree: true),
            onSkipHour: viewModel.skipOneHour,
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PetSelector(
                pets: pets,
                selectedPetId: selected.id,
                onSelect: viewModel.selectPet,
              ),
              const SizedBox(height: 16),
              PetDetailCard(
                pet: selected,
                hasBall: viewModel.hasBall,
              ),
              const SizedBox(height: 16),
              PetActionsGrid(
                isBusy: viewModel.isBusy,
                onFeed: () => _openFeedSheet(context),
                onPlay: viewModel.play,
                onSleep: viewModel.sleep,
                onSkipHour: viewModel.skipOneHour,
                onAdopt: () => _handleAdoptTap(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openFeedSheet(BuildContext context) async {
    final items = viewModel.availableFeedItems;
    if (items.isEmpty) {
      viewModel.notifyNoFeedItems();
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text(
                  'Pilih Item dari Inventory',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              for (final item in items)
                ListTile(
                  leading: Icon(_iconForCategory(item.category)),
                  title: Text(item.displayName),
                  trailing: Chip(label: Text('x${item.count}')),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    viewModel.feed(item.itemId);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  void _handleAdoptTap(BuildContext context) {
    if (!viewModel.canStartAdoption()) return;
    _openAdoptDialog(context, isFree: false);
  }

  Future<void> _openAdoptDialog(
    BuildContext context, {
    required bool isFree,
  }) async {
    final controller = TextEditingController();
    final submittedName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            isFree ? 'Adopsi Gratis' : 'Adopsi Peliharaan (150 Koin)',
          ),
          content: TextField(
            controller: controller,
            maxLength: 12,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nama peliharaan baru',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text),
              child: const Text('Adopsi'),
            ),
          ],
        );
      },
    );
    controller.dispose();

    if (submittedName != null) {
      await viewModel.adoptPet(submittedName);
    }
  }

  static IconData _iconForCategory(FeedItemCategory category) =>
      switch (category) {
        FeedItemCategory.food => Icons.restaurant,
        FeedItemCategory.medicine => Icons.medication,
        FeedItemCategory.supplement => Icons.bolt,
      };
}
