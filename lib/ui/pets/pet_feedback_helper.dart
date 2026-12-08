import 'package:flutter/material.dart';

import 'pet_view_model.dart';

void showPendingPetFeedback(BuildContext context, PetViewModel viewModel) {
  final feedbacks = viewModel.consumeFeedback();
  if (feedbacks.isEmpty) return;

  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    for (final item in feedbacks) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(item.message),
          backgroundColor: item.isError ? Colors.red.shade700 : null,
        ),
      );
    }
  });
}
