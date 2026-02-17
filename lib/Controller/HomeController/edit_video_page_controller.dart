import 'dart:io';
import 'package:e_learning/Controller/HomeController/video_record_controller.dart';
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
    _loadVideosFromGallery();
  }

  void _loadVideosFromGallery() {
    if (Get.isRegistered<VideoCameraController>()) {
      final ctrl = Get.find<VideoCameraController>();
      if (ctrl.selectedVideos.isNotEmpty) {
        for (var xfile in ctrl.selectedVideos) {
          if (xfile.path.isNotEmpty && !videoPaths.contains(xfile.path)) {
            videoPaths.add(xfile.path);
          }
        }
        ctrl.selectedVideos.clear();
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
    final XFile? video = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 10),
    );
    if (video != null && video.path.isNotEmpty) {
      videoPaths.add(video.path);
      selectedIndex.value = videoPaths.length - 1;
      Get.snackbar('Added', 'Video added', snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> addMultipleVideosFromGallery() async {
    final List<XFile> picked = await _picker.pickMultipleMedia();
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
      Get.snackbar(
        'Added',
        '$added video(s) added',
        snackPosition: SnackPosition.BOTTOM,
      );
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
    Get.snackbar(
      'Removed',
      'Video removed',
      snackPosition: SnackPosition.BOTTOM,
    );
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
      Get.snackbar('Added', 'Audio added', snackPosition: SnackPosition.BOTTOM);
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
        Get.snackbar('Added', '$added audio(s) added', snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to pick audio', snackPosition: SnackPosition.BOTTOM);
    }
  }

  void addAudioFromRecording(String path) {
    if (path.isNotEmpty && File(path).existsSync()) {
      audioPaths.insert(0, path);
      audioPaths.refresh();
      selectedAudioIndex.value = 0;
      Get.snackbar('Added', 'Recording added', snackPosition: SnackPosition.BOTTOM);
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
    Get.snackbar('Removed', 'Audio removed', snackPosition: SnackPosition.BOTTOM);
  }
}
