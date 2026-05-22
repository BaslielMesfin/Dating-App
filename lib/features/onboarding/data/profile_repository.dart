import 'package:supabase_flutter/supabase_flutter.dart';

/// Repository for profile CRUD operations against the Supabase `profiles` table.
class ProfileRepository {
  final SupabaseClient _client;

  ProfileRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  /// Fetch a profile by user ID.
  Future<Map<String, dynamic>?> getProfile(String userId) async {
    final response = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    return response;
  }

  /// Update profile fields. Only sends the provided fields.
  Future<void> updateProfile(
      String userId, Map<String, dynamic> data) async {
    await _client
        .from('profiles')
        .update(data)
        .eq('id', userId);
  }

  /// Save personality quiz answers.
  /// Each answer has: dimension, self_answer, partner_preference_answer, is_flexible.
  Future<void> savePersonalityAnswers(
    String userId,
    List<Map<String, dynamic>> answers,
  ) async {
    // Delete existing answers first to allow re-doing the quiz
    await _client
        .from('personality_answers')
        .delete()
        .eq('profile_id', userId);

    // Insert new answers
    final rows = answers.map((a) => {
          ...a,
          'profile_id': userId,
        }).toList();

    await _client.from('personality_answers').insert(rows);
  }

  /// Save partner preferences.
  Future<void> savePartnerPreferences(
    String userId,
    Map<String, dynamic> prefs,
  ) async {
    // Upsert to handle both insert and update
    await _client.from('partner_preferences').upsert({
      ...prefs,
      'profile_id': userId,
    });
  }

  /// Check if the user has completed onboarding by checking
  /// if essential fields are filled.
  Future<bool> isOnboardingComplete(String userId) async {
    final profile = await getProfile(userId);
    if (profile == null) return false;

    return profile['name'] != null &&
        profile['gender'] != null &&
        profile['date_of_birth'] != null &&
        profile['city'] != null &&
        profile['personality_type'] != null &&
        profile['is_active'] == true;
  }
}
