import 'package:flutter/material.dart';

import '../pet_view_model.dart';

/// Pemilih peliharaan aktif dari 1–3 peliharaan yang dimiliki (FR-PET-01, UI-02).
class PetSelector extends StatelessWidget {
  const PetSelector({
    super.key,
    required this.pets,
    required this.selectedPetId,
    required this.onSelect,
  });

  final List<PetUiModel> pets;
  final String selectedPetId;
  final Future<void> Function(String petId) onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final pet in pets)
          ChoiceChip(
            label: Text(
              pet.onExpedition ? '${pet.name} (Ekspedisi)' : pet.name,
            ),
            selected: pet.id == selectedPetId,
            onSelected: (_) => onSelect(pet.id),
          ),
      ],
    );
  }
}
