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
  @override
  void initState() {
    super.initState();
    widget.viewModel.init();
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
                child: Chip(
                  label: Text('Coins: ${vm.balance}'),
                ),
              ),
              if (widget.onOpenWallet != null)
                IconButton(
                  onPressed: widget.onOpenWallet,
                  icon: const Icon(Icons.account_balance_wallet),
                  tooltip: 'Wallet',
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
                                subtitle: Text('Harga: ${item.price} koin'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ElevatedButton(
                                      onPressed: vm.isSubmitting
                                          ? null
                                          : () => vm.buyItem(
                                                item: item,
                                                quantity: 1,
                                                hour: hour,
                                              ),
                                      child: const Text('Beli ×1'),
                                    ),
                                    if (!item.isToy) ...[
                                      const SizedBox(width: 6),
                                      OutlinedButton(
                                        onPressed: vm.isSubmitting
                                            ? null
                                            : () => vm.buyItem(
                                                  item: item,
                                                  quantity: 3,
                                                  hour: hour,
                                                ),
                                        child: const Text('Beli ×3'),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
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
                                title: Text('${entry.name} (×${entry.quantity})'),
                                subtitle: Text('Jual: +${entry.sellPrice} koin'),
                                trailing: ElevatedButton(
                                  onPressed: vm.isSubmitting
                                      ? null
                                      : () => vm.sellItem(
                                            item: entry.item,
                                            quantity: 1,
                                            hour: hour,
                                          ),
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