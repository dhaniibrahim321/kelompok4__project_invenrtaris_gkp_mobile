import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/navigation/main_shell.dart';
import '../../../../core/widgets/core_widgets.dart';
import '../providers/auth_provider.dart';
import 'login_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isInitializing) {
          return Scaffold(
            body: LoadingView(message: 'Memeriksa sesi login...'),
          );
        }

        if (auth.isAuthenticated) {
          return MainShell();
        }

        return LoginPage();
      },
    );
  }
}
