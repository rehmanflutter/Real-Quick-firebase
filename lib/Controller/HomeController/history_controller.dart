import 'dart:io';
import 'package:e_learning/core/Service/firestore_service.dart';
import 'package:e_learning/core/Service/local_history_service.dart';
import 'package:e_learning/core/Service/storage_service.dart';
import 'package:e_learning/Model/history_video_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class HistoryController extends GetxController {
  final StorageService _storageService = StorageService();
  final FirestoreService _firestoreService = FirestoreService();
  final LocalHistoryService _localHistory = LocalHistoryService();

  final historyVideos = <HistoryVideoModel>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  String? get _userId => FirebaseAuth.instance.currentUser?.uid;

  Future<void> loadHistory() async {
    isLoading.value = true;
    try {
      final uid = _userId ?? 'guest';
      final localList = await _localHistory.loadHistory(userId: uid);
      if (uid != 'guest') {
        final firebaseList = await _firestoreService.getVideoHistory(uid);
        final merged = <String, HistoryVideoModel>{};
        for (final v in [...localList, ...firebaseList]) {
          if (!merged.containsKey(v.id)) merged[v.id] = v;
        }
        historyVideos.value = merged.values.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } else {
        historyVideos.value = localList;
      }
    } catch (e) {
      final uid = _userId ?? 'guest';
      historyVideos.value = await _localHistory.loadHistory(userId: uid);
    } finally {
      isLoading.value = false;
    }
  }

  /// Save exported video to history (local always, Firebase if signed in).
  /// Each call creates a new entry (CapCut-style: every export = new saved video in Firebase).
  Future<bool> saveExportedVideoToHistory({
    required String localFilePath,
    required String title,
    int durationSeconds = 0,
    int videoClipsCount = 1,
    int audioTracksCount = 0,
    int captionsCount = 0,
  }) async {
    final file = File(localFilePath);
    if (!file.existsSync()) return false;

    final fileSize = await file.length();
    final uid = _userId ?? 'guest';
    final id = '${uid}_${DateTime.now().millisecondsSinceEpoch}';

    String downloadUrl = '';
    if (uid != 'guest') {
      try {
        final url = await _storageService.uploadExportedVideo(file, uid);
        downloadUrl = url ?? '';
      } catch (_) {}
    }

    final video = HistoryVideoModel(
      id: id,
      userId: uid,
      title: title,
      downloadUrl: downloadUrl,
      localPath: localFilePath,
      durationSeconds: durationSeconds,
      fileSizeBytes: fileSize,
      createdAt: DateTime.now(),
      videoClipsCount: videoClipsCount,
      audioTracksCount: audioTracksCount,
      captionsCount: captionsCount,
    );

    try {
      await _localHistory.saveToHistory(video);
      historyVideos.insert(0, video);
      if (uid != 'guest') {
        try {
          await _firestoreService.saveVideoToHistory(video);
        } catch (_) {}
      }
      Get.snackbar('Saved', 'Video saved to history', snackPosition: SnackPosition.BOTTOM);
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to save: $e', snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  Future<void> deleteFromHistory(String id) async {
    try {
      final uid = _userId ?? 'guest';
      await _localHistory.removeFromHistory(uid, id);
      historyVideos.removeWhere((v) => v.id == id);
      if (uid != 'guest') {
        try {
          await _firestoreService.deleteVideoFromHistory(uid, id);
        } catch (_) {}
      }
      Get.snackbar('Deleted', 'Removed from history', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete', snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> refresh() => loadHistory();
}
