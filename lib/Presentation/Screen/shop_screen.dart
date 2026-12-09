import 'package:flutter/material.dart';

import '../../Domain/Model/shop_item.dart';
import '../ViewModel/shop_view_model.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({
    super.key,
    required this.viewModel,
    required this.currentHourProvider,
    this.onOpenWallet,
  });

  final ShopViewModel viewModel;
  final int Function() currentHourProvider;
  final VoidCallback? onOpenWallet;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final Map<String, int> _quantities = {};

  int _quantityFor(ShopItem item) => _quantities[item.id] ?? 1;

  String _effectText(ShopItem item) {
    if (item.isFood) {
      return 'Efek: Lapar −${item.hungerEffect ?? 0}';
    }
    if (item.isMedicine) {
      return 'Efek: Lapar −${item.hungerEffect ?? 30}, '
          'Senang +${item.happinessEffect ?? 30}';
    }
    if (item.isVitamin) {
      return 'Efek: Energi +${item.energyEffect ?? 40}';
    }
    if (item.isToy) {
      return 'Efek: Bermain +25 Senang';
    }
    return 'Efek item';
  }

  void _showFeedback(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Future<void> _loadCatalog() async {
    await widget.viewModel.init();
    if (!mounted || !widget.viewModel.hasCatalogError) return;
    _showFeedback(widget.viewModel.feedbackMessage!, isError: true);
  }

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final hour = widget.currentHourProvider();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Shop'),
            actions: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: ActionChip(
                  label: Text('Coins: ${vm.balance} • Hour $hour'),
                  onPressed: widget.onOpenWallet,
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              if (vm.isSubmitting) const LinearProgressIndicator(),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Tas: ${vm.totalItemCount}/10'),
                    if (vm.feedbackMessage != null)
                      Flexible(
                        child: Text(
                          vm.feedbackMessage!,
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            color: vm.isError
                                ? Theme.of(context).colorScheme.error
                                : Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: vm.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        children: [
                          const Text(
                            'Katalog Toko',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...vm.catalog.map(
                            (ShopItem item) => Card(
                              child: ListTile(
                                title: Text(item.name),
                                subtitle: Text(
                                  'Harga: ${item.price} koin\n${_effectText(item)}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    DropdownButton<int>(
                                      value: _quantityFor(item),
                                      items: List.generate(
                                        5,
                                        (index) => DropdownMenuItem(
                                          value: index + 1,
                                          child: Text('${index + 1}'),
                                        ),
                                      ),
                                      onChanged: vm.isSubmitting
                                          ? null
                                          : (value) {
                                              if (value != null) {
                                                setState(() {
                                                  _quantities[item.id] = value;
                                                });
                                              }
                                            },
                                    ),
                                    const SizedBox(width: 6),
                                    ElevatedButton(
                                      onPressed: vm.isSubmitting
                                          ? null
                                          : () async {
                                              await vm.buyItem(
                                                item: item,
                                                quantity: _quantityFor(item),
                                                hour: hour,
                                              );
                                              if (!mounted ||
                                                  vm.feedbackMessage == null) {
                                                return;
                                              }
                                              _showFeedback(
                                                vm.feedbackMessage!,
                                                isError: vm.isError,
                                              );
                                            },
                                      child: const Text('Beli'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (vm.hasCatalogError)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: OutlinedButton.icon(
                                onPressed: vm.isLoading ? null : _loadCatalog,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Coba Lagi'),
                              ),
                            ),
                          const SizedBox(height: 16),
                          const Text(
                            'Tas (Jual Item)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...vm.inventoryItems.map(
                            (entry) => Card(
                              child: ListTile(
                                title: Text(
                                  '${entry.name} (×${entry.quantity})',
                                ),
                                subtitle: Text(
                                  'Jual: +${entry.sellPrice} koin',
                                ),
                                trailing: ElevatedButton(
                                  onPressed: vm.isSubmitting
                                      ? null
                                      : () async {
                                          await vm.sellItem(
                                            item: entry.item,
                                            quantity: 1,
                                            hour: hour,
                                          );
                                          if (!mounted ||
                                              vm.feedbackMessage == null) {
                                            return;
                                          }
                                          _showFeedback(
                                            vm.feedbackMessage!,
                                            isError: vm.isError,
                                          );
                                        },
                                  child: const Text('Jual 1'),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
