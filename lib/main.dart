import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/config/supabase_config.dart';
import 'core/di/app_providers.dart';
import 'core/navigation/main_shell.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await SupabaseConfig.initialize();

  runApp(const SigkpApp());
}

class SigkpApp extends StatelessWidget {
  const SigkpApp({super.key});

  @override
  Widget build(BuildContext context) {
    final providers = buildAppProviders();

    final materialApp = MaterialApp(
      title: 'SIGKP Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // Akan diganti ke AuthGate() pada branch `feat/auth`.
      home: const MainShell(),
    );

    if (providers.isEmpty) {
      return materialApp;
    }

    return MultiProvider(
      providers: providers,
      child: materialApp,
    );
  }
}
