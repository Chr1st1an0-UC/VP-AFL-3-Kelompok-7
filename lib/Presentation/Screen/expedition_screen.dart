import 'package:flutter/material.dart';

import '../ViewModel/expedition_view_model.dart';

class ExpeditionScreen extends StatefulWidget {
  const ExpeditionScreen({
    super.key,
    required this.viewModel,
  });

  final ExpeditionViewModel viewModel;

  @override
  State<ExpeditionScreen> createState() => _ExpeditionScreenState();
}

class _ExpeditionScreenState extends State<ExpeditionScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.init();
  }

  void _showPendingMessageIfAny(BuildContext context) {
    final vm = widget.viewModel;
    final text = vm.message;
    if (text == null) return;
    final isError = vm.isMessageError;
    vm.clearMessage();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(text),
            backgroundColor:
                isError ? Theme.of(context).colorScheme.error : null,
          ),
        );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        _showPendingMessageIfAny(context);
        final vm = widget.viewModel;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Ekspedisi'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildPetSelectorSection(context, vm),
              if (vm.pendingRewards.isNotEmpty) ...[
                const SizedBox(height: 20),
                _buildPendingRewardsSection(context, vm),
              ],
              if (vm.runningExpeditions.isNotEmpty) ...[
                const SizedBox(height: 20),
                _buildRunningExpeditionsSection(context, vm),
              ],
              const SizedBox(height: 20),
              _buildDestinationsSection(context, vm),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPetSelectorSection(
    BuildContext context,
    ExpeditionViewModel vm,
  ) {
    final pets = vm.pets;
    final selectedId = vm.selectedPetId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pilih Peliharaan',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        if (pets.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Belum ada peliharaan untuk dikirim berekspedisi.'),
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final pet in pets)
                ChoiceChip(
                  selected: pet.id == selectedId,
                  label: Text(
                    '${pet.name} (${vm.stageLabel(pet.stage)} • E:${pet.energy} • ${vm.statusLabel(pet.status)})',
                  ),
                  onSelected: (_) => vm.selectPet(pet.id),
                ),
            ],
          ),
      ],
    );
  }

  Widget _buildPendingRewardsSection(
    BuildContext context,
    ExpeditionViewModel vm,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hadiah Siap Diklaim',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        for (final reward in vm.pendingRewards)
          Card(
            child: ListTile(
              leading: const Icon(Icons.card_giftcard),
              title: Text(reward.destinationName),
              subtitle: Text('Peliharaan: ${reward.petName}'),
              trailing: FilledButton(
                onPressed: vm.isClaiming(reward.id)
                    ? null
                    : () => vm.claimReward(reward.id),
                child: vm.isClaiming(reward.id)
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Claim'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRunningExpeditionsSection(
    BuildContext context,
    ExpeditionViewModel vm,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sedang Berekspedisi',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        for (final expedition in vm.runningExpeditions)
          Card(
            child: ListTile(
              leading: const Icon(Icons.explore),
              title: Text(
                '${vm.petNameFor(expedition.petId)} — ${expedition.destinationName}',
              ),
              subtitle: Text(
                'Sisa ${vm.remainingHoursFor(expedition)} jam (selesai jam ${expedition.endHour})',
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDestinationsSection(
    BuildContext context,
    ExpeditionViewModel vm,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daftar Destinasi',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        if (vm.isLoadingDestinations)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (vm.destinationsError != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    vm.destinationsError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: vm.retryLoadDestinations,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
        else if (vm.destinations.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Belum ada destinasi tersedia.'),
            ),
          )
        else
          for (final destination in vm.destinations)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          destination.name,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        Chip(
                          label: Text('${destination.durationHours} jam'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Syarat: Min. tahap ${vm.stageLabel(destination.minStage)} • '
                      'Min. energi ${destination.minEnergy} • '
                      'Biaya energi ${destination.energyCost}',
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hadiah: ${destination.minCoins}–${destination.maxCoins} koin (+ peluang item)',
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: vm.selectedPet == null
                            ? null
                            : () => vm.depart(destination),
                        icon: const Icon(Icons.hiking),
                        label: const Text('Depart'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
