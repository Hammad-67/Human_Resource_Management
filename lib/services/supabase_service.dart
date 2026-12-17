import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  // Override per-environment without code changes, e.g.
  // flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
  // The defaults keep the existing demo project working out of the box.
  // The anon key is publishable by design; RLS policies are the real guard.
  // Never put a service_role key here.
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://scbeetksohdkvpnafldd.supabase.co',
  );
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InNjYmVldGtzb2hka3ZwbmFmbGRkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTM2NDcxNjUsImV4cCI6MjEwOTIyMzE2NX0.lwTuQgZHcLewyj6ItbGi1Qp_oUqq6WYokKSExOCYMHc',
  );

  static bool _isInitialized = false;
  static bool get isInitialized => _isInitialized;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        // ignore: deprecated_member_use
        anonKey: supabaseAnonKey,
      );
      _isInitialized = true;
    } catch (e) {
      // If already initialized or during tests
      _isInitialized = true;
    }
  }

  static SupabaseClient? _testClient;

  static SupabaseClient get client {
    if (_testClient != null) return _testClient!;
    try {
      return Supabase.instance.client;
    } catch (_) {
      _testClient = SupabaseClient(
        supabaseUrl,
        supabaseAnonKey,
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      return _testClient!;
    }
  }
}
