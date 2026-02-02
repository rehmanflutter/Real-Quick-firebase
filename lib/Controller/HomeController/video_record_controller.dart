import 'dart:async';
import 'package:camera/camera.dart';
import 'package:e_learning/View/Home/widgets/vide_preview_page.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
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
      recordingDuration.value =
          Duration(seconds: recordingDuration.value.inSeconds + 1);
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
        Get.snackbar('Error', 'No cameras available.', snackPosition: SnackPosition.BOTTOM);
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
    if (cameraController == null || !cameraController!.value.isInitialized) return;
    if (isRecording.value) return;

    try {
      await cameraController!.startVideoRecording();
      isRecording.value = true;
      showNextButton.value = false;
      _startRecordingTimer();
    } catch (e) {
      Get.snackbar('Error', 'Could not start recording.', snackPosition: SnackPosition.BOTTOM);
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
      Get.snackbar('Error', 'Failed to save video.', snackPosition: SnackPosition.BOTTOM);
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
      final current = cameraController?.description.lensDirection ?? CameraLensDirection.back;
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
}
