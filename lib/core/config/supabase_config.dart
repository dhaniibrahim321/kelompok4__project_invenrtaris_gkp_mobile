import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Konfigurasi terpusat untuk inisialisasi Supabase dari file `.env`
/// (atau fallback `--dart-define` saat build/CI).
final class SupabaseConfig {
  SupabaseConfig._();

  static const String _envUrlFallback = String.fromEnvironment('SUPABASE_URL');
  static const String _envAnonKeyFallback = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static bool _isConfigured = false;
  static String? _configError;

  static bool get isConfigured => _isConfigured;
  static String? get configError => _configError;

  static SupabaseClient get client {
    if (!_isConfigured) {
      throw StateError(
        _configError ??
            'Supabase belum dikonfigurasi. Isi SUPABASE_URL dan SUPABASE_ANON_KEY di file .env.',
      );
    }
    return Supabase.instance.client;
  }

  static Future<void> initialize() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (e) {
      debugPrint('Info: file .env tidak ditemukan atau gagal dimuat ($e).');
    }

    final url = (dotenv.maybeGet('SUPABASE_URL') ?? _envUrlFallback).trim();
    final anonKey =
        (dotenv.maybeGet('SUPABASE_ANON_KEY') ?? _envAnonKeyFallback).trim();

    final isPlaceholder = url.isEmpty ||
        anonKey.isEmpty ||
        url.contains('your-project-id') ||
        anonKey.contains('your-supabase-anon-key');

    if (isPlaceholder) {
      _isConfigured = false;
      _configError =
          'SUPABASE_URL atau SUPABASE_ANON_KEY di file .env belum diisi nilai proyek Supabase yang valid.';
      return;
    }

    await Supabase.initialize(
      url: url,
      publishableKey: anonKey,
    );
    _isConfigured = true;
    _configError = null;
  }
}
