import 'dart:io';
import 'package:e_learning/Controller/HomeController/video_record_controller.dart';
import 'package:flutter/services.dart';
import 'package:e_learning/Model/caption_model.dart';
import 'package:e_learning/Model/draft_model.dart';
import 'package:e_learning/Model/edit_feature_model.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class EditVideoPageController extends GetxController {
  final videoPaths = <String>[].obs;
  final selectedIndex = 0.obs;
  final audioPaths = <String>[].obs;
  final selectedAudioIndex = 0.obs;
  final captionItems = <CaptionModel>[].obs;
  final selectedCaptionIndex = 0.obs;
  final lastSelectedSection = 'video'.obs;

  final ImagePicker _picker = ImagePicker();

  List editFeature = [
    EditFeatureModel(image: AppImages.trim, title: 'Trim'),
    EditFeatureModel(image: AppImages.deteled, title: 'Delete'),
    EditFeatureModel(image: AppImages.groupsound, title: 'Audio'),
    EditFeatureModel(image: AppImages.capction, title: 'Captions'),
    EditFeatureModel(image: AppImages.record, title: 'Record'),
    EditFeatureModel(image: AppImages.exports, title: 'Import'),
    EditFeatureModel(image: AppImages.aIVoiceover, title: 'AI voiceover'),
  ];

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is DraftModel) {
      loadFromDraft(args);
    } else {
      _loadVideosFromGallery();
      _loadVideoFromHistory();
    }
  }

  void _loadVideoFromHistory() {
    final path = Get.arguments;
    if (path is String && path.isNotEmpty && File(path).existsSync()) {
      loadVideoFromHistory(path);
    }
  }

  void loadFromDraft(DraftModel draft) {
    videoPaths.clear();
    for (final p in draft.videoPaths) {
      if (File(p).existsSync()) videoPaths.add(p);
    }
    audioPaths.clear();
    for (final p in draft.audioPaths) {
      if (File(p).existsSync()) audioPaths.add(p);
    }
    captionItems.clear();
    captionItems.addAll(draft.captionItems);
    selectedIndex.value = videoPaths.isEmpty ? 0 : 0;
    selectedAudioIndex.value = 0;
    selectedCaptionIndex.value = 0;
    videoPaths.refresh();
    audioPaths.refresh();
    captionItems.refresh();
  }

  void loadVideoFromHistory(String path) {
    final normalized = path.startsWith('file://') ? path.replaceFirst('file://', '') : path;
    if (normalized.isNotEmpty && File(normalized).existsSync()) {
      videoPaths.clear();
      videoPaths.add(File(normalized).absolute.path);
      selectedIndex.value = 0;
      selectedAudioIndex.value = 0;
      selectedCaptionIndex.value = 0;
      lastSelectedSection.value = 'video';
      videoPaths.refresh();
    }
  }

  /// Clear all composition data (videos, audio, captions). Call after save/back so next open is fresh.
  void clearAll() {
    videoPaths.clear();
    selectedIndex.value = 0;
    audioPaths.clear();
    selectedAudioIndex.value = 0;
    captionItems.clear();
    selectedCaptionIndex.value = 0;
    lastSelectedSection.value = 'video';
    videoPaths.refresh();
    audioPaths.refresh();
    captionItems.refresh();
  }

  void _loadVideosFromGallery() {
    loadFromCameraSelection();
  }

  /// Call when opening edit page so first-time and returning users both get camera-selected videos.
  void loadFromCameraSelection() {
    if (Get.isRegistered<VideoCameraController>()) {
      final ctrl = Get.find<VideoCameraController>();
      if (ctrl.selectedVideos.isNotEmpty) {
        for (var xfile in ctrl.selectedVideos) {
          if (xfile.path.isNotEmpty && !videoPaths.contains(xfile.path)) {
            videoPaths.add(xfile.path);
          }
        }
        ctrl.selectedVideos.clear();
        if (videoPaths.isNotEmpty) {
          selectedIndex.value = 0;
          videoPaths.refresh();
        }
      }
    }
  }

  void addVideoFromRecording(String path) {
    if (path.isNotEmpty && File(path).existsSync()) {
      videoPaths.insert(0, path);
      videoPaths.refresh();
      selectedIndex.value = 0;
    }
  }

  Future<void> addVideoFromGallery() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 10),
      );
      if (video != null && video.path.isNotEmpty) {
        videoPaths.add(video.path);
        selectedIndex.value = videoPaths.length - 1;
      }
    } on PlatformException catch (e) {
      if (e.code == 'channel-error' || (e.message != null && (e.message!.contains('pickMedia') || e.message!.contains('pickVideos')))) {
        final result = await FilePicker.platform.pickFiles(type: FileType.video, allowMultiple: false);
        if (result != null && result.files.isNotEmpty) {
          final path = result.files.single.path;
          if (path != null && path.isNotEmpty && File(path).existsSync() && !videoPaths.contains(path)) {
            videoPaths.add(path);
            selectedIndex.value = videoPaths.length - 1;
          }
        }
      } else {
        rethrow;
      }
    }
  }

  Future<void> addMultipleVideosFromGallery() async {
    List<XFile> picked = <XFile>[];
    try {
      picked = await _picker.pickMultipleMedia();
    } on PlatformException catch (e) {
      if (e.code == 'channel-error' || (e.message != null && (e.message!.contains('pickMedia') || e.message!.contains('pickVideos')))) {
        final result = await FilePicker.platform.pickFiles(type: FileType.video, allowMultiple: true);
        if (result != null && result.files.isNotEmpty) {
          for (final f in result.files) {
            final path = f.path;
            if (path != null && path.isNotEmpty && File(path).existsSync()) {
              picked.add(XFile(path));
            }
          }
        }
      } else {
        rethrow;
      }
    }
    if (picked.isEmpty) return;
    int added = 0;
    for (var file in picked) {
      final path = file.path;
      if (path.isEmpty) continue;
      final mimeType = file.mimeType ?? '';
      final lower = path.toLowerCase();
      final isVideo =
          mimeType.startsWith('video/') ||
          lower.endsWith('.mp4') ||
          lower.endsWith('.mov') ||
          lower.endsWith('.avi') ||
          lower.endsWith('.mkv') ||
          lower.endsWith('.m4v') ||
          lower.contains('video');
      if (isVideo && !videoPaths.contains(path)) {
        videoPaths.add(path);
        added++;
      }
    }
    if (added > 0) {
      videoPaths.refresh();
      selectedIndex.value = videoPaths.length - 1;
    }
  }

  void selectVideo(int index) {
    if (index >= 0 && index < videoPaths.length) {
      selectedIndex.value = index;
      lastSelectedSection.value = 'video';
      selectedIndex.refresh();
      lastSelectedSection.refresh();
    }
  }

  void removeVideoAt(int index) {
    if (index < 0 || index >= videoPaths.length) return;
    videoPaths.removeAt(index);
    videoPaths.refresh();
    if (videoPaths.isEmpty) {
      selectedIndex.value = 0;
      return;
    }
    if (selectedIndex.value >= videoPaths.length) {
      selectedIndex.value = videoPaths.length - 1;
    }
    if (selectedIndex.value == index && index > 0) {
      selectedIndex.value = index - 1;
    }
  }

  void replaceVideoAt(int index, String newPath) {
    if (index < 0 || index >= videoPaths.length) return;
    final normalized = newPath.startsWith('file://')
        ? newPath.replaceFirst('file://', '')
        : newPath;
    if (File(normalized).existsSync()) {
      videoPaths[index] = File(normalized).absolute.path;
      selectedIndex.value = index;
      videoPaths.refresh();
    }
  }

  String? get selectedVideoPath {
    if (videoPaths.isEmpty) return null;
    final idx = selectedIndex.value;
    if (idx < 0 || idx >= videoPaths.length) return null;
    final path = videoPaths[idx];
    final normalized = path.startsWith('file://')
        ? path.replaceFirst('file://', '')
        : path;
    return File(normalized).existsSync()
        ? File(normalized).absolute.path
        : null;
  }

  int? get nextVideoIndex {
    if (videoPaths.isEmpty) return null;
    final next = selectedIndex.value + 1;
    if (next >= videoPaths.length) return null;
    return next;
  }

  void addAudio(String path) {
    if (path.isNotEmpty && File(path).existsSync() && !audioPaths.contains(path)) {
      audioPaths.add(path);
      audioPaths.refresh();
      selectedAudioIndex.value = audioPaths.length - 1;
    }
  }

  Future<void> addMultipleAudiosFromGallery() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: true,
      );
      if (result == null || result.files.isEmpty) return;
      int added = 0;
      for (var f in result.files) {
        final path = f.path;
        if (path != null && path.isNotEmpty && File(path).existsSync() && !audioPaths.contains(path)) {
          audioPaths.add(path);
          added++;
        }
      }
      if (added > 0) {
        audioPaths.refresh();
        selectedAudioIndex.value = audioPaths.length - 1;
      }
    } catch (e) {}
  }

  void addAudioFromRecording(String path) {
    final normalized = path.startsWith('file://')
        ? path.replaceFirst('file://', '')
        : path;
    if (normalized.isNotEmpty && File(normalized).existsSync()) {
      final absPath = File(normalized).absolute.path;
      if (!audioPaths.contains(absPath)) {
        audioPaths.insert(0, absPath);
        audioPaths.refresh();
        selectedAudioIndex.value = 0;
        lastSelectedSection.value = 'audio';
        lastSelectedSection.refresh();
      }
    }
  }

  void selectAudio(int index) {
    if (index >= 0 && index < audioPaths.length) {
      selectedAudioIndex.value = index;
      lastSelectedSection.value = 'audio';
      selectedAudioIndex.refresh();
      lastSelectedSection.refresh();
    }
  }

  String? get selectedAudioPath {
    if (audioPaths.isEmpty) return null;
    final idx = selectedAudioIndex.value;
    if (idx < 0 || idx >= audioPaths.length) return null;
    final path = audioPaths[idx];
    return File(path).existsSync() ? path : null;
  }

  void removeAudioAt(int index) {
    if (index < 0 || index >= audioPaths.length) return;
    audioPaths.removeAt(index);
    audioPaths.refresh();
    if (audioPaths.isEmpty) {
      selectedAudioIndex.value = 0;
      return;
    }
    if (selectedAudioIndex.value >= audioPaths.length) selectedAudioIndex.value = audioPaths.length - 1;
    if (selectedAudioIndex.value == index && index > 0) selectedAudioIndex.value = index - 1;
  }

  void addCaption(CaptionModel caption) {
    if (caption.text.trim().isEmpty) return;
    captionItems.add(caption);
    captionItems.refresh();
    selectedCaptionIndex.value = captionItems.length - 1;
    lastSelectedSection.value = 'caption';
    lastSelectedSection.refresh();
  }

  void selectCaption(int index) {
    if (index >= 0 && index < captionItems.length) {
      selectedCaptionIndex.value = index;
      lastSelectedSection.value = 'caption';
      selectedCaptionIndex.refresh();
      lastSelectedSection.refresh();
    }
  }

  void moveVideoLeft(int index) {
    if (index <= 0 || index >= videoPaths.length) return;
    final temp = videoPaths[index];
    videoPaths[index] = videoPaths[index - 1];
    videoPaths[index - 1] = temp;
    if (selectedIndex.value == index) selectedIndex.value = index - 1;
    else if (selectedIndex.value == index - 1) selectedIndex.value = index;
    videoPaths.refresh();
  }

  void moveVideoRight(int index) {
    if (index < 0 || index >= videoPaths.length - 1) return;
    final temp = videoPaths[index];
    videoPaths[index] = videoPaths[index + 1];
    videoPaths[index + 1] = temp;
    if (selectedIndex.value == index) selectedIndex.value = index + 1;
    else if (selectedIndex.value == index + 1) selectedIndex.value = index;
    videoPaths.refresh();
  }

  void moveAudioLeft(int index) {
    if (index <= 0 || index >= audioPaths.length) return;
    final temp = audioPaths[index];
    audioPaths[index] = audioPaths[index - 1];
    audioPaths[index - 1] = temp;
    if (selectedAudioIndex.value == index) selectedAudioIndex.value = index - 1;
    else if (selectedAudioIndex.value == index - 1) selectedAudioIndex.value = index;
    audioPaths.refresh();
  }

  void moveAudioRight(int index) {
    if (index < 0 || index >= audioPaths.length - 1) return;
    final temp = audioPaths[index];
    audioPaths[index] = audioPaths[index + 1];
    audioPaths[index + 1] = temp;
    if (selectedAudioIndex.value == index) selectedAudioIndex.value = index + 1;
    else if (selectedAudioIndex.value == index + 1) selectedAudioIndex.value = index;
    audioPaths.refresh();
  }

  void moveCaptionLeft(int index) {
    if (index <= 0 || index >= captionItems.length) return;
    final temp = captionItems[index];
    captionItems[index] = captionItems[index - 1];
    captionItems[index - 1] = temp;
    if (selectedCaptionIndex.value == index) selectedCaptionIndex.value = index - 1;
    else if (selectedCaptionIndex.value == index - 1) selectedCaptionIndex.value = index;
    captionItems.refresh();
  }

  void moveCaptionRight(int index) {
    if (index < 0 || index >= captionItems.length - 1) return;
    final temp = captionItems[index];
    captionItems[index] = captionItems[index + 1];
    captionItems[index + 1] = temp;
    if (selectedCaptionIndex.value == index) selectedCaptionIndex.value = index + 1;
    else if (selectedCaptionIndex.value == index + 1) selectedCaptionIndex.value = index;
    captionItems.refresh();
  }

  /// Update caption at index (e.g. after double-tap edit on video).
  void updateCaptionAt(int index, CaptionModel caption) {
    if (index < 0 || index >= captionItems.length) return;
    captionItems[index] = caption;
    captionItems.refresh();
  }

  void removeCaptionAt(int index) {
    if (index < 0 || index >= captionItems.length) return;
    captionItems.removeAt(index);
    captionItems.refresh();
    if (captionItems.isEmpty) {
      selectedCaptionIndex.value = 0;
      return;
    }
    if (selectedCaptionIndex.value >= captionItems.length) selectedCaptionIndex.value = captionItems.length - 1;
    if (selectedCaptionIndex.value == index && index > 0) selectedCaptionIndex.value = index - 1;
  }

  CaptionModel? get selectedCaption {
    if (captionItems.isEmpty) return null;
    final idx = selectedCaptionIndex.value;
    if (idx < 0 || idx >= captionItems.length) return null;
    return captionItems[idx];
  }
}
