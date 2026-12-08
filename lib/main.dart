import 'package:flutter/material.dart';

import 'Presentation/Screen/app_shell.dart';
import 'dependencies.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dependencies = AppDependencies();
  await dependencies.init();
  await dependencies.petViewModel.init();
  runApp(PiaraKuApp(dependencies: dependencies));
}

class PiaraKuApp extends StatelessWidget {
  const PiaraKuApp({
    super.key,
    required this.dependencies,
  });

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PiaraKu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: AppShell(
        petViewModel: dependencies.petViewModel,
        shopViewModel: dependencies.shopViewModel,
        walletViewModel: dependencies.walletViewModel,
        expeditionViewModel: dependencies.expeditionViewModel,
        achievementViewModel: dependencies.achievementViewModel,
      ),
    );
  }
}
