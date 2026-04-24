import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Handles all Firebase Storage uploads for the Kallisto app.
/// Paths:
///   profiles/{uid}/avatar.jpg         — user profile photo
///   labors/{uid}/{laborId}/photo.jpg  — labor worker photo
///   projects/{uid}/{projectId}/images/{filename} — project images
class StorageService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final ImagePicker _picker = ImagePicker();

  static String? get _uid => _auth.currentUser?.uid;

  // ─── Pick image from gallery/camera ────────────────────────────────────────
  static Future<XFile?> pickImage({ImageSource source = ImageSource.gallery}) async {
    return await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1024,
    );
  }

  // ─── Upload bytes to a Storage path ────────────────────────────────────────
  static Future<String?> _uploadFile({
    required String path,
    required Uint8List bytes,
    required String contentType,
  }) async {
    try {
      final ref = _storage.ref().child(path);
      final task = await ref.putData(bytes, SettableMetadata(contentType: contentType));
      return await task.ref.getDownloadURL();
    } catch (e) {
      return null;
    }
  }

  // ─── Upload user avatar ─────────────────────────────────────────────────────
  /// Picks an image from gallery and uploads to Firebase Storage.
  /// Returns the public download URL, or null on failure.
  static Future<String?> uploadAvatar() async {
    if (_uid == null) return null;
    final file = await pickImage();
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return await _uploadFile(
      path: 'profiles/$_uid/avatar.jpg',
      bytes: bytes,
      contentType: 'image/jpeg',
    );
  }

  // ─── Upload labor photo ─────────────────────────────────────────────────────
  static Future<String?> uploadLaborPhoto(String laborId) async {
    if (_uid == null) return null;
    final file = await pickImage();
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return await _uploadFile(
      path: 'labors/$_uid/$laborId/photo.jpg',
      bytes: bytes,
      contentType: 'image/jpeg',
    );
  }

  // ─── Upload project image ───────────────────────────────────────────────────
  static Future<String?> uploadProjectImage(String projectId, {String? filename}) async {
    if (_uid == null) return null;
    final file = await pickImage();
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final name = filename ?? 'image_${DateTime.now().millisecondsSinceEpoch}.jpg';
    return await _uploadFile(
      path: 'projects/$_uid/$projectId/images/$name',
      bytes: bytes,
      contentType: 'image/jpeg',
    );
  }

  // ─── Upload from raw bytes (for web file input) ─────────────────────────────
  static Future<String?> uploadBytesAsAvatar(Uint8List bytes) async {
    if (_uid == null) return null;
    return await _uploadFile(
      path: 'profiles/$_uid/avatar.jpg',
      bytes: bytes,
      contentType: 'image/jpeg',
    );
  }
}
