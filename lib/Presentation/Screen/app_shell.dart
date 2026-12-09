import 'package:flutter/material.dart';

import '../../ui/pets/first_name_screen.dart';
import '../../ui/pets/pet_screen.dart';
import '../../ui/pets/pet_view_model.dart';
import '../ViewModel/achievement_view_model.dart';
import '../ViewModel/expedition_view_model.dart';
import '../ViewModel/shop_view_model.dart';
import '../ViewModel/wallet_view_model.dart';
import '../Widget/achievement_banner.dart';
import 'achievement_screen.dart';
import 'expedition_screen.dart';
import 'shop_screen.dart';
import 'wallet_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.petViewModel,
    required this.shopViewModel,
    required this.walletViewModel,
    required this.expeditionViewModel,
    required this.achievementViewModel,
  });

  final PetViewModel petViewModel;
  final ShopViewModel shopViewModel;
  final WalletViewModel walletViewModel;
  final ExpeditionViewModel expeditionViewModel;
  final AchievementViewModel achievementViewModel;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  void _openWallet(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WalletScreen(viewModel: widget.walletViewModel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.petViewModel,
        widget.walletViewModel,
        widget.achievementViewModel,
      ]),
      builder: (context, _) {
        final petVm = widget.petViewModel;
        final walletVm = widget.walletViewModel;
        final achievementVm = widget.achievementViewModel;

        if (!petVm.hasPets && petVm.hour == 0) {
          return FirstNameScreen(viewModel: petVm);
        }

        final pages = [
          PetScreen(viewModel: petVm),
          ShopScreen(
            viewModel: widget.shopViewModel,
            currentHourProvider: () => petVm.hour,
            onOpenWallet: () => _openWallet(context),
          ),
          ExpeditionScreen(viewModel: widget.expeditionViewModel),
          AchievementScreen(viewModel: achievementVm),
        ];

        return Scaffold(
          appBar: AppBar(
            title: Text('PiaraKu • Hari ${petVm.day} (Jam ${petVm.hour})'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: ActionChip(
                  avatar: const Icon(Icons.monetization_on, size: 18),
                  label: Text('${walletVm.balance}'),
                  tooltip: 'Buka Wallet',
                  onPressed: () => _openWallet(context),
                ),
              ),
              IconButton(
                onPressed: () => _openWallet(context),
                icon: const Icon(Icons.account_balance_wallet),
                tooltip: 'Wallet',
              ),
            ],
          ),
          body: Column(
            children: [
              if (achievementVm.hasBanner)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: AchievementBanner(viewModel: achievementVm),
                ),
              Expanded(
                child: IndexedStack(
                  index: _currentIndex,
                  children: pages,
                ),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.pets_outlined),
                selectedIcon: Icon(Icons.pets),
                label: 'Pets',
              ),
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'Shop',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Ekspedisi',
              ),
              NavigationDestination(
                icon: Icon(Icons.emoji_events_outlined),
                selectedIcon: Icon(Icons.emoji_events),
                label: 'Pencapaian',
              ),
            ],
          ),
        );
      },
    );
  }
}
