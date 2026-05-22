import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository for fetching interests seed data and saving user selections.
class InterestsRepository {
  final SupabaseClient _client;

  InterestsRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  /// Fetch all interests from the seed table, ordered by category.
  Future<List<Map<String, dynamic>>> getAllInterests() async {
    final response = await _client
        .from('interests')
        .select()
        .order('category')
        .order('name');
    return List<Map<String, dynamic>>.from(response);
  }

  /// Save user's selected interests to profile_interests junction table.
  Future<void> saveProfileInterests(
    String userId,
    List<Map<String, dynamic>> selections,
  ) async {
    // Delete existing selections first
    await _client
        .from('profile_interests')
        .delete()
        .eq('profile_id', userId);

    // Insert new selections
    final rows = selections.map((s) => {
          'profile_id': userId,
          'interest_id': s['interest_id'],
          if (s['personal_photo_url'] != null)
            'personal_photo_url': s['personal_photo_url'],
        }).toList();

    if (rows.isNotEmpty) {
      await _client.from('profile_interests').insert(rows);
    }
  }

  /// Get user's selected interests.
  Future<List<Map<String, dynamic>>> getProfileInterests(
      String userId) async {
    final response = await _client
        .from('profile_interests')
        .select('*, interests(*)')
        .eq('profile_id', userId);
    return List<Map<String, dynamic>>.from(response);
  }
}
