import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ── Upload Profile Image ──
  Future<String?> uploadProfileImage(File imageFile, String uid) async {
    try {
      final ref = _storage.ref().child('profile_images/$uid.jpg');

      // Upload file
      await ref.putFile(imageFile);

      // Get download URL
      final downloadUrl = await ref.getDownloadURL();

      print('✅ Image uploaded: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      print('❌ Upload error: $e');
      return null;
    }
  }

  // ── Upload Exported Video ──
  Future<String?> uploadExportedVideo(File videoFile, String uid) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ref = _storage.ref().child('videos/$uid/export_$timestamp.mp4');
      await ref.putFile(videoFile);
      final downloadUrl = await ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('❌ Video upload error: $e');
      return null;
    }
  }

  // ── Upload SCORM ZIP ──
  Future<String?> uploadScormZip(File zipFile, String uid) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ref = _storage.ref().child('scorm_packages/$uid/scorm_$timestamp.zip');
      await ref.putFile(zipFile);
      return await ref.getDownloadURL();
    } catch (e) {
      print('❌ SCORM upload error: $e');
      return null;
    }
  }

  // ── Delete Profile Image ──
  Future<bool> deleteProfileImage(String uid) async {
    try {
      final ref = _storage.ref().child('profile_images/$uid.jpg');
      await ref.delete();
      print('✅ Image deleted');
      return true;
    } catch (e) {
      print('❌ Delete error: $e');
      return false;
    }
  }
}
