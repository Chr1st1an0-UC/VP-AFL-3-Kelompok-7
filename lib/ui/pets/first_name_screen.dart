import 'package:flutter/material.dart';

import 'pet_feedback_helper.dart';
import 'pet_view_model.dart';

class FirstNameScreen extends StatefulWidget {
  const FirstNameScreen({super.key, required this.viewModel});

  final PetViewModel viewModel;

  @override
  State<FirstNameScreen> createState() => _FirstNameScreenState();
}

class _FirstNameScreenState extends State<FirstNameScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    await widget.viewModel.adoptPet(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PiaraKu')),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          showPendingPetFeedback(context, widget.viewModel);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(Icons.pets, size: 56),
                        const SizedBox(height: 16),
                        Text(
                          'Selamat datang di PiaraKu!',
                          style: Theme.of(context).textTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Beri nama peliharaan pertamamu (1–12 karakter).',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _controller,
                          maxLength: 12,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _submit(),
                          decoration: const InputDecoration(
                            labelText: 'Nama peliharaan',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: widget.viewModel.isBusy ? null : _submit,
                          icon: const Icon(Icons.check),
                          label: const Text('Mulai Pelihara'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
