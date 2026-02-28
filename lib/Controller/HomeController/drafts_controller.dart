import 'dart:io';
import 'package:e_learning/Model/caption_model.dart';
import 'package:e_learning/Model/draft_model.dart';
import 'package:e_learning/core/Service/firestore_service.dart';
import 'package:e_learning/core/Service/local_drafts_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';

class DraftsController extends GetxController {
  final LocalDraftsService _localDrafts = LocalDraftsService();
  final FirestoreService _firestore = FirestoreService();

  final draftsList = <DraftModel>[].obs;
  final isLoading = false.obs;

  String? get _userId => FirebaseAuth.instance.currentUser?.uid;

  @override
  void onInit() {
    super.onInit();
    loadDrafts();
  }

  Future<void> loadDrafts() async {
    isLoading.value = true;
    try {
      final uid = _userId ?? 'guest';
      final localList = await _localDrafts.loadDrafts(userId: uid);
      if (uid != 'guest') {
        try {
          final firebaseList = await _firestore.getDrafts(uid);
          final firebaseModels = firebaseList
              .map((m) => DraftModel.fromMap(m))
              .where((d) => d.id.isNotEmpty)
              .toList();
          final merged = <String, DraftModel>{};
          for (final d in [...localList, ...firebaseModels]) {
            if (!merged.containsKey(d.id) ||
                d.updatedAt.isAfter(merged[d.id]!.updatedAt)) {
              merged[d.id] = d;
            }
          }
          draftsList.value = merged.values.toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        } catch (_) {
          draftsList.value = localList;
        }
      } else {
        draftsList.value = localList;
      }
    } finally {
      isLoading.value = false;
    }
  }

  /// Save current composition as draft (from Edit screen back).
  Future<bool> saveDraftFromComposition({
    required String title,
    required List<String> videoPaths,
    required List<String> audioPaths,
    required List<CaptionModel> captionItems,
  }) async {
    if (videoPaths.isEmpty && audioPaths.isEmpty && captionItems.isEmpty) {
      return false;
    }
    final uid = _userId ?? 'guest';
    final id = '${uid}_draft_${DateTime.now().millisecondsSinceEpoch}';
    final now = DateTime.now();
    String? thumbnailPath;
    if (videoPaths.isNotEmpty) {
      try {
        final firstVideo = videoPaths.first;
        if (File(firstVideo).existsSync()) {
          final dir = await getApplicationDocumentsDirectory();
          final thumbDir = Directory('${dir.path}/draft_thumbnails');
          if (!await thumbDir.exists()) await thumbDir.create(recursive: true);
          final out = await VideoThumbnail.thumbnailFile(
            video: firstVideo,
            thumbnailPath: thumbDir.path,
            maxWidth: 400,
            quality: 60,
            timeMs: 0,
          );
          thumbnailPath = out.path;
        }
      } catch (_) {}
    }
    final draft = DraftModel(
      id: id,
      userId: uid,
      title: title,
      videoPaths: List.from(videoPaths),
      audioPaths: List.from(audioPaths),
      captionItems: List.from(captionItems),
      createdAt: now,
      updatedAt: now,
      thumbnailPath: thumbnailPath,
    );
    try {
      await _localDrafts.saveDraft(draft);
      if (uid != 'guest') {
        try {
          await _firestore.saveDraft(draft.toMap());
        } catch (_) {}
      }
      draftsList.insert(0, draft);
      Get.snackbar('Saved', 'Draft saved', snackPosition: SnackPosition.BOTTOM);
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to save draft', snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  Future<void> deleteDraft(String id) async {
    try {
      final uid = _userId ?? 'guest';
      await _localDrafts.removeDraft(uid, id);
      draftsList.removeWhere((d) => d.id == id);
      if (uid != 'guest') {
        try {
          await _firestore.deleteDraft(uid, id);
        } catch (_) {}
      }
      Get.snackbar('Deleted', 'Draft removed', snackPosition: SnackPosition.BOTTOM);
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete draft', snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> refresh() => loadDrafts();
}
