import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/auth_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;

    await context.read<AuthProvider>().signIn(
          username: _usernameController.text,
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 3.2, sigmaY: 3.2),
            child: Image.asset(
              'assets/images/login_image.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF1F1A3A).withValues(alpha: 0.78),
                  Color(0xFF2D2554).withValues(alpha: 0.68),
                  Color(0xFF18142E).withValues(alpha: 0.86),
                ],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/logo_gkp.png',
                        height: 86,
                        fit: BoxFit.contain,
                      ),
                      Text(
                        'KELOLA INVENTARIS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.08,
                          letterSpacing: -0.7,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'GUDANG KOSMETIK PURWOKERTO',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFE6E0FF),
                          height: 1.22,
                          letterSpacing: -0.2,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Pantau stok gudang, rak display, dan masa kedaluwarsa secara rapi dan terkendali.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: Color(0xFFEDE9FE),
                        ),
                      ),
                      SizedBox(height: 22),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Color(0xFF0F0B24).withValues(alpha: 0.28),
                              blurRadius: 28,
                              offset: Offset(0, 12),
                            ),
                          ],
                        ),
                        padding: EdgeInsets.all(22),
                        child: Form(
                          key: _formKey,
                          child: AutofillGroup(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Masuk ke Akun',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Gunakan username dan password akun SIGKP Anda.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                if (!SupabaseConfig.isConfigured) ...[
                                  SizedBox(height: 14),
                                  _NoticeBanner(
                                    icon: Icons.info_outline_rounded,
                                    backgroundColor: AppColors.warningBg,
                                    foregroundColor: AppColors.warningText,
                                    message:
                                        'Konfigurasi Supabase di file .env belum diisi. Isi SUPABASE_URL dan SUPABASE_ANON_KEY terlebih dahulu.',
                                  ),
                                ],
                                if (auth.errorMessage != null) ...[
                                  SizedBox(height: 14),
                                  _NoticeBanner(
                                    icon: Icons.error_outline_rounded,
                                    backgroundColor: AppColors.dangerBg,
                                    foregroundColor: AppColors.dangerText,
                                    message: auth.errorMessage!,
                                    onDismiss: auth.clearError,
                                  ),
                                ],
                                SizedBox(height: 20),
                                TextFormField(
                                  controller: _usernameController,
                                  enabled: !auth.isLoading,
                                  textInputAction: TextInputAction.next,
                                  autofillHints: [AutofillHints.username],
                                  decoration: InputDecoration(
                                    labelText: 'Username',
                                    hintText: 'Contoh: admin atau staf',
                                    prefixIcon: Icon(Icons.person_outline_rounded),
                                  ),
                                  onChanged: (_) => auth.clearError(),
                                  validator: (value) {
                                    final v = value?.trim() ?? '';
                                    if (v.isEmpty) {
                                      return 'Username wajib diisi.';
                                    }
                                    if (v.contains(' ')) {
                                      return 'Username tidak boleh mengandung spasi.';
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: 14),
                                TextFormField(
                                  controller: _passwordController,
                                  enabled: !auth.isLoading,
                                  obscureText: _obscurePassword,
                                  textInputAction: TextInputAction.done,
                                  autofillHints: [AutofillHints.password],
                                  onFieldSubmitted: (_) => _submit(),
                                  onChanged: (_) => auth.clearError(),
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    hintText: 'Masukkan password',
                                    prefixIcon: Icon(Icons.lock_outline_rounded),
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        setState(() {
                                          _obscurePassword = !_obscurePassword;
                                        });
                                      },
                                      tooltip: _obscurePassword
                                          ? 'Tampilkan password'
                                          : 'Sembunyikan password',
                                      icon: Icon(
                                        _obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Password wajib diisi.';
                                    }
                                    if (value.length < 6) {
                                      return 'Password minimal 6 karakter.';
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: 22),
                                FilledButton(
                                  onPressed: auth.isLoading ? null : _submit,
                                  child: auth.isLoading
                                      ? SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text('Masuk'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.message,
    this.onDismiss,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final String message;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: foregroundColor),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: foregroundColor,
                fontSize: 12.5,
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (onDismiss != null)
            GestureDetector(
              onTap: onDismiss,
              child: Icon(Icons.close_rounded, size: 18, color: foregroundColor),
            ),
        ],
      ),
    );
  }
}
