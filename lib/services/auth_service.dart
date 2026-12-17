import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class AuthService {
  final SupabaseClient _client = SupabaseService.client;

  User? get currentUser => _client.auth.currentUser;
  String? get currentUserId => _client.auth.currentUser?.id;
  bool get isAuthenticated => _client.auth.currentUser != null;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      if (response.user == null || response.session == null) {
        throw Exception('Sign-in did not create a session. Please try again.');
      }
      return response;
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception(
          'Failed to sign in. Please check your credentials and internet connection.');
    }
  }

  /// Creates an auth user on a throwaway client so the HR admin's own
  /// session is not replaced. Returns the new user's id.
  /// Note: if email confirmation is enabled in Supabase, the employee must
  /// confirm their email before first sign-in.
  Future<String> createUserAccount({
    required String email,
    required String password,
  }) async {
    final tempClient = SupabaseClient(
      SupabaseService.supabaseUrl,
      SupabaseService.supabaseAnonKey,
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    try {
      final res = await tempClient.auth.signUp(
        email: email.trim(),
        password: password,
      );
      final user = res.user;
      if (user == null || user.identities == null || user.identities!.isEmpty) {
        throw Exception(
          'Could not create login for $email. The email may already be registered.',
        );
      }
      return user.id;
    } on AuthException catch (e) {
      throw Exception(e.message);
    } finally {
      await tempClient.auth.signOut();
      tempClient.dispose();
    }
  }

  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (_) {
      // Ignore errors on sign out
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Could not send password reset email. Please try again.');
    }
  }
}
