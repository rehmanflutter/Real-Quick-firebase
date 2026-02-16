import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:e_learning/Routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:e_learning/View/Home/widgets/vide_preview_page.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class VideoCameraController extends GetxController {
  CameraController? cameraController;
  final isRecording = false.obs;
  final isInitialized = false.obs;
  final recordedVideoPath = ''.obs;
  final showNextButton = false.obs;
  final recordingDuration = Duration.zero.obs;
  List<CameraDescription>? cameras;

  Timer? _recordingTimer;

  Future<void> disposeCamera() async {
    isInitialized.value = false;
    await _disposeCameraOnly();
  }

  Future<void> _disposeCameraOnly() async {
    _stopRecordingTimer();
    if (cameraController != null) {
      try {
        if (isRecording.value) {
          await cameraController!.stopVideoRecording();
          isRecording.value = false;
        }
        await cameraController!.dispose();
      } catch (_) {}
      cameraController = null;
    }
  }

  void _startRecordingTimer() {
    _recordingTimer?.cancel();
    recordingDuration.value = Duration.zero;
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      recordingDuration.value = Duration(
        seconds: recordingDuration.value.inSeconds + 1,
      );
    });
  }

  void _stopRecordingTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
    recordingDuration.value = Duration.zero;
  }

  String get formattedRecordingDuration {
    final d = recordingDuration.value;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> initializeCamera() async {
    if (cameraController != null && cameraController!.value.isInitialized) {
      isInitialized.value = true;
      return;
    }

    try {
      final cameraStatus = await Permission.camera.request();
      final micStatus = await Permission.microphone.request();

      if (!cameraStatus.isGranted) {
        Get.snackbar(
          'Permission Required',
          'Camera permission is required.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      if (!micStatus.isGranted) {
        Get.snackbar(
          'Permission Required',
          'Microphone permission is required.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      cameras = await availableCameras();
      if (cameras == null || cameras!.isEmpty) {
        Get.snackbar(
          'Error',
          'No cameras available.',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      await _initCameraWithLens(CameraLensDirection.back);
      isInitialized.value = true;
    } catch (e) {
      Get.snackbar(
        'Camera Error',
        'Failed to start camera. Try again.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _initCameraWithLens(CameraLensDirection direction) async {
    final target = cameras!.firstWhere(
      (c) => c.lensDirection == direction,
      orElse: () => cameras!.first,
    );

    cameraController = CameraController(
      target,
      ResolutionPreset.high,
      enableAudio: true,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await cameraController!.initialize();
  }

  Future<void> startRecording() async {
    if (cameraController == null || !cameraController!.value.isInitialized)
      return;
    if (isRecording.value) return;

    try {
      await cameraController!.startVideoRecording();
      isRecording.value = true;
      showNextButton.value = false;
      _startRecordingTimer();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Could not start recording.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> stopRecording() async {
    if (cameraController == null || !isRecording.value) return;

    try {
      final video = await cameraController!.stopVideoRecording();
      isRecording.value = false;
      _stopRecordingTimer();
      final path = video.path;
      recordedVideoPath.value = path;
      showNextButton.value = true;

      if (path.isNotEmpty) {
        goToVideoPreview(path);
      }
    } catch (e) {
      isRecording.value = false;
      _stopRecordingTimer();
      Get.snackbar(
        'Error',
        'Failed to save video.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void goToVideoPreview(String path) {
    if (path.isEmpty) return;

    // 1. Hide camera preview first to avoid CameraException
    isInitialized.value = false;

    // 2. After UI rebuilds, dispose camera and navigate
    SchedulerBinding.instance.addPostFrameCallback((_) async {
      await _disposeCameraOnly();
      recordedVideoPath.value = '';
      showNextButton.value = false;

      Get.off(
        () => VideoPreviewScreen(videoPath: path),
        transition: Transition.fadeIn,
        duration: const Duration(milliseconds: 150),
      );
    });
  }

  Future<void> switchCamera() async {
    if (isRecording.value) return;
    if (cameras == null || cameras!.length < 2) return;

    try {
      final current =
          cameraController?.description.lensDirection ??
          CameraLensDirection.back;
      final next = current == CameraLensDirection.back
          ? CameraLensDirection.front
          : CameraLensDirection.back;

      isInitialized.value = false;
      await _disposeCameraOnly();
      await _initCameraWithLens(next);
      isInitialized.value = true;
    } catch (e) {
      isInitialized.value = false;
      initializeCamera();
    }
  }

  @override
  void onClose() {
    _recordingTimer?.cancel();
    _disposeCameraOnly();
    super.onClose();
  }

  ////////////////////////
  ///
  ///
  ///
  ///
  ///
  ///

  final ImagePicker _picker = ImagePicker();

  var selectedVideos = <XFile>[].obs;
  var isLoading = false.obs;

  // Pick single video
  Future<void> pickSingleVideo() async {
    try {
      isLoading.value = true;

      // Request permission
      final status = await Permission.photos.request();

      if (!status.isGranted) {
        Get.snackbar(
          'Permission Denied',
          'Please allow access to photos to pick videos from gallery. Open Settings to grant access.',
          snackPosition: SnackPosition.BOTTOM,
          mainButton: TextButton(
            onPressed: () => openAppSettings(),
            child: const Text('Open Settings'),
          ),
        );
        isLoading.value = false;
        return;
      }

      // Pick video
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );

      if (video != null) {
        selectedVideos.add(video);
        Get.snackbar(
          'Success',
          'Video selected',
          snackPosition: SnackPosition.BOTTOM,
        );
      }

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      print('Error picking video: $e');
      Get.snackbar(
        'Error',
        'Failed to pick video',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Pick multiple videos
  Future<void> pickMultipleVideos(BuildContext context) async {
    try {
      isLoading.value = true;

      // Request permission
      final status = await Permission.photos.request();

      if (!status.isGranted) {
        Get.snackbar(
          'Permission Denied',
          'Please allow access to photos to pick videos from gallery. Open Settings to grant access.',
          snackPosition: SnackPosition.BOTTOM,
          mainButton: TextButton(
            onPressed: () => openAppSettings(),
            child: const Text('Open Settings'),
          ),
        );
        isLoading.value = false;
        return;
      }

      // Pick multiple videos
      final List<XFile> videos = await _picker.pickMultipleMedia(
        imageQuality: 100,
      );

      if (videos.isNotEmpty) {
        for (var file in videos) {
          final path = file.path;
          if (path.isEmpty) continue;
          final mime = file.mimeType ?? '';
          final lower = path.toLowerCase();
          final isVideo = mime.startsWith('video/') ||
              lower.endsWith('.mp4') || lower.endsWith('.mov') ||
              lower.endsWith('.avi') || lower.endsWith('.mkv') || lower.endsWith('.m4v');
          if (isVideo) selectedVideos.add(file);
        }

        Navigator.pushNamed(context, AppRoutes.editVideoPage);
        Get.snackbar(
          'Success',
          '${videos.length} video(s) selected',
          snackPosition: SnackPosition.BOTTOM,
        );
      }

      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      print('Error picking videos: $e');
      Get.snackbar(
        'Error',
        'Failed to pick videos',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  // Remove video from list
  void removeVideo(int index) {
    selectedVideos.removeAt(index);
    Get.snackbar(
      'Removed',
      'Video removed from selection',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Clear all videos
  void clearAllVideos() {
    selectedVideos.clear();
    Get.snackbar(
      'Cleared',
      'All videos removed',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Get video file size
  Future<String> getVideoSize(XFile video) async {
    final file = File(video.path);
    final bytes = await file.length();
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(2)} MB';
  }
}

///////
///
///
///
///

class VideoPickerController extends GetxController {}
