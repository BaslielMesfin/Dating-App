import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

/// Utility for picking, compressing, and uploading images to Supabase Storage.
class ImageUtils {
  ImageUtils._();

  static final ImagePicker _picker = ImagePicker();

  /// Pick an image from the gallery.
  static Future<File?> pickFromGallery() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    if (image == null) return null;
    return File(image.path);
  }

  /// Pick an image from the camera.
  static Future<File?> pickFromCamera() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.front,
    );
    if (image == null) return null;
    return File(image.path);
  }

  /// Compress an image file for upload.
  /// Targets max 800px width and 80% quality for bandwidth-friendly uploads.
  static Future<File?> compressImage(File file) async {
    final String targetPath =
        '${file.parent.path}/compressed_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final XFile? compressed = await FlutterImageCompress.compressAndGetFile(
      file.absolute.path,
      targetPath,
      minWidth: 800,
      minHeight: 800,
      quality: 80,
      format: CompressFormat.jpeg,
    );

    if (compressed == null) return null;
    return File(compressed.path);
  }

  /// Upload a file to Supabase Storage and return the public URL.
  static Future<String> uploadToStorage({
    required String bucket,
    required String path,
    required File file,
  }) async {
    final storage = Supabase.instance.client.storage;

    await storage.from(bucket).upload(
          path,
          file,
          fileOptions: const FileOptions(
            cacheControl: '3600',
            upsert: true,
          ),
        );

    final String publicUrl = storage.from(bucket).getPublicUrl(path);
    return publicUrl;
  }
}
