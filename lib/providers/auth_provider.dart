import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

/// Emits [AuthState] changes from Supabase.
final authStateProvider = StreamProvider<AuthState>((ref) {
  return SupabaseService.authStateChanges;
});

/// The currently signed-in [User], or null.
final currentUserProvider = Provider<User?>((ref) {
  return SupabaseService.currentUser;
});
