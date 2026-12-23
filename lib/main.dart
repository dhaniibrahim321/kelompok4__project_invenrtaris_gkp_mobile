import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/config/supabase_config.dart';
import 'core/di/app_providers.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await SupabaseConfig.initialize();

  runApp(SigkpApp());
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
      scrollBehavior: const _NoOverscrollBehavior(),
      home: AuthGate(),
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

class _NoOverscrollBehavior extends MaterialScrollBehavior {
  const _NoOverscrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const ClampingScrollPhysics();
  }
}
