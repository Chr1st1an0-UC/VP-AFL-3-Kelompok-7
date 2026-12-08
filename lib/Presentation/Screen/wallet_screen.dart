import 'package:flutter/material.dart';
import '../ViewModel/wallet_view_model.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({
    super.key,
    required this.viewModel,
  });

  final WalletViewModel viewModel;

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadWallet();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;
        final txs = vm.transactions;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Wallet'),
          ),
          body: vm.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Saldo Saat Ini'),
                          const SizedBox(height: 4),
                          Text(
                            '${vm.balance} Coins',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: txs.isEmpty
                          ? const Center(child: Text('Belum ada transaksi'))
                          : ListView.builder(
                              itemCount: txs.length,
                              itemBuilder: (context, index) {
                                final tx = txs[index];
                                final sign = tx.amount >= 0 ? '+' : '';
                                return ListTile(
                                  title: Text(tx.description),
                                  subtitle: Text('Hour ${tx.hour}'),
                                  trailing: Text(
                                    '$sign${tx.amount}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: tx.amount >= 0
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}