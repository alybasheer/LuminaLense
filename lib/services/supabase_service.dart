import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  // TODO: Add your Supabase URL here
  static const String SUPABASE_URL = 'https://gjvbezlojdfmwoprhtaa.supabase.co';

  // TODO: Add your Supabase API Key here
  static const String SUPABASE_API_KEY =
      'sb_publishable_dDcQBLvER2DFEQAJ3OYuKA_nmUwdkQQ';

  // TODO: Add your AoN (API on Node) configuration here if needed
  static const String AON_CONFIG =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImdqdmJlemxvamRmbXdvcHJodGFhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjkwMDI3MjEsImV4cCI6MjA4NDU3ODcyMX0.dqIs2TNX1YwpXf384LWdsHo2B9Id640EZcCxxY9xLAM';

  static final SupabaseService _instance = SupabaseService._internal();

  late SupabaseClient _supabaseClient;

  factory SupabaseService() {
    return _instance;
  }

  SupabaseService._internal();

  /// Initialize Supabase client
  Future<void> initialize() async {
    await Supabase.initialize(
      url: SUPABASE_URL,
      anonKey: SUPABASE_API_KEY,
    );
    _supabaseClient = Supabase.instance.client;
  }

  SupabaseClient get client => _supabaseClient;

  // ==================== AUTHENTICATION ====================

  /// Sign up new user with email and password
  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabaseClient.auth.signUp(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Sign in user with email and password
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabaseClient.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Sign out current user
  Future<void> signOut() async {
    try {
      await _supabaseClient.auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  /// Get current user
  User? getCurrentUser() {
    return _supabaseClient.auth.currentUser;
  }

  /// Check if user is authenticated
  bool isAuthenticated() {
    return _supabaseClient.auth.currentUser != null;
  }

  /// Reset password with email (sends a reset link)
  Future<void> resetPassword({required String email}) async {
    try {
      await _supabaseClient.auth.resetPasswordForEmail(email);
    } catch (e) {
      rethrow;
    }
  }

  /// Change password for the currently signed-in user
  Future<void> changePassword({required String newPassword}) async {
    try {
      await _supabaseClient.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } catch (e) {
      rethrow;
    }
  }

  // ==================== HISTORY ====================

  /// Add entry to history
  Future<void> addToHistory({
    required String userId,
    required String action,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _supabaseClient.from('history').insert({
        'user_id': userId,
        'action': action,
        'data': data,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      rethrow;
    }
  }

  /// Get user history
  Future<List<Map<String, dynamic>>> getHistory({
    required String userId,
    int limit = 50,
  }) async {
    try {
      final response = await _supabaseClient
          .from('history')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(limit);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Delete history entry
  Future<void> deleteHistoryEntry({required String id}) async {
    try {
      await _supabaseClient.from('history').delete().eq('id', id);
    } catch (e) {
      rethrow;
    }
  }

  /// Clear all user history
  Future<void> clearHistory({required String userId}) async {
    try {
      await _supabaseClient.from('history').delete().eq('user_id', userId);
    } catch (e) {
      rethrow;
    }
  }

  // ==================== EXTRACT ====================

  /// Get current extract/active task
  Future<Map<String, dynamic>?> getCurrentExtract({
    required String userId,
  }) async {
    try {
      final response = await _supabaseClient
          .from('extracts')
          .select()
          .eq('user_id', userId)
          .eq('status', 'active')
          .single();
      return response;
    } catch (e) {
      if (e.toString().contains('NoRows')) {
        return null;
      }
      rethrow;
    }
  }

  /// Create new extract
  Future<Map<String, dynamic>> createExtract({
    required String userId,
    required String title,
    required Map<String, dynamic> content,
  }) async {
    try {
      final response = await _supabaseClient
          .from('extracts')
          .insert({
        'user_id': userId,
        'title': title,
        'content': content,
        'status': 'active',
        'created_at': DateTime.now().toIso8601String(),
      })
          .select()
          .single();
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// Update extract
  Future<void> updateExtract({
    required String extractId,
    required Map<String, dynamic> updates,
  }) async {
    try {
      await _supabaseClient
          .from('extracts')
          .update(updates)
          .eq('id', extractId);
    } catch (e) {
      rethrow;
    }
  }

  /// Get extract by ID
  Future<Map<String, dynamic>?> getExtract({required String extractId}) async {
    try {
      final response = await _supabaseClient
          .from('extracts')
          .select()
          .eq('id', extractId)
          .single();
      return response;
    } catch (e) {
      if (e.toString().contains('NoRows')) {
        return null;
      }
      rethrow;
    }
  }

  /// Get all extracts for user
  Future<List<Map<String, dynamic>>> getUserExtracts({
    required String userId,
  }) async {
    try {
      final response = await _supabaseClient
          .from('extracts')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  /// Delete extract
  Future<void> deleteExtract({required String extractId}) async {
    try {
      await _supabaseClient.from('extracts').delete().eq('id', extractId);
    } catch (e) {
      rethrow;
    }
  }

  /// Complete/close extract
  Future<void> completeExtract({required String extractId}) async {
    try {
      await _supabaseClient
          .from('extracts')
          .update({'status': 'completed'}).eq('id', extractId);
    } catch (e) {
      rethrow;
    }
  }
}