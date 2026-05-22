import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/supabase_constants.dart';
import '../../../core/utils/image_utils.dart';

/// Repository for photo upload and retrieval.
class PhotoRepository {
  final SupabaseClient _client;

  PhotoRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  /// Upload a photo: compress → upload to storage → save to photos table.
  /// Returns the photo URL.
  Future<String> uploadPhoto({
    required String userId,
    required File file,
    required bool isPrimary,
    required int displayOrder,
  }) async {
    // Compress the image
    final compressed = await ImageUtils.compressImage(file);
    final uploadFile = compressed ?? file;

    // Generate unique path
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final path = '$userId/photo_${displayOrder}_$timestamp.jpg';

    // Upload to Supabase Storage
    final publicUrl = await ImageUtils.uploadToStorage(
      bucket: SupabaseConstants.photosBucket,
      path: path,
      file: uploadFile,
    );

    // Save to photos table
    await _client.from('photos').insert({
      'profile_id': userId,
      'photo_url': publicUrl,
      'is_primary': isPrimary,
      'display_order': displayOrder,
    });

    // Clean up compressed file
    if (compressed != null && compressed.existsSync()) {
      compressed.deleteSync();
    }

    return publicUrl;
  }

  /// Get all photos for a user, ordered by display_order.
  Future<List<Map<String, dynamic>>> getPhotos(String userId) async {
    final response = await _client
        .from('photos')
        .select()
        .eq('profile_id', userId)
        .order('display_order');
    return List<Map<String, dynamic>>.from(response);
  }

  /// Delete a photo by its ID.
  Future<void> deletePhoto(String photoId) async {
    await _client.from('photos').delete().eq('id', photoId);
  }

  /// Set a photo as primary and unset all others.
  Future<void> setPrimary(String userId, String photoId) async {
    // Unset all
    await _client
        .from('photos')
        .update({'is_primary': false})
        .eq('profile_id', userId);
    // Set the one
    await _client
        .from('photos')
        .update({'is_primary': true})
        .eq('id', photoId);
  }
}
