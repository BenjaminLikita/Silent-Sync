import 'package:supabase_flutter/supabase_flutter.dart';

/// Thin wrapper around the Supabase client for auth.
class SupabaseService {
  static SupabaseClient get _client => Supabase.instance.client;

  // ── Auth ────────────────────────────────────────────────────────────────────

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  static Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    return _client.auth.signUp(email: email, password: password);
  }

  static Future<void> signOut() async {
    await _client.auth.signOut();
  }

  static User? get currentUser => _client.auth.currentUser;

  static Stream<AuthState> get authStateChanges =>
      _client.auth.onAuthStateChange;

  // Note: Focus block CRUD removed as schedule is now local-only.
}
