import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/config/supabase_config.dart';

/// Stage 2 Supabase service layer for Auth, Catalog, Bookings, and Realtime Chat.
class SupabaseRepository {
  SupabaseClient get _client => SupabaseConfig.client;

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUpCustomer({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) {
    return _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName, 'phone': phone},
    );
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<void> resetPassword(String email) =>
      _client.auth.resetPasswordForEmail(email);

  Future<Map<String, dynamic>?> fetchProfileWithRole(String userId) async {
    final profile = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (profile == null) return null;

    final roleRow = await _client
        .from('user_roles')
        .select('role')
        .eq('user_id', userId)
        .maybeSingle();

    return {
      ...profile,
      'role': roleRow?['role'] ?? 'customer',
    };
  }

  Future<List<Map<String, dynamic>>> fetchActiveCatalog() async {
    final rows = await _client
        .from('catalog_items')
        .select('*, categories(name, slug)')
        .eq('is_active', true);
    return List<Map<String, dynamic>>.from(rows);
  }

  Future<List<Map<String, dynamic>>> fetchActivePackages() async {
    final rows =
        await _client.from('packages').select().eq('is_active', true);
    return List<Map<String, dynamic>>.from(rows);
  }

  RealtimeChannel subscribeToMessages({
    required String conversationId,
    required void Function(Map<String, dynamic> payload) onMessage,
  }) {
    return _client
        .channel('messages:$conversationId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: conversationId,
          ),
          callback: (payload) => onMessage(payload.newRecord),
        )
        .subscribe();
  }
}
