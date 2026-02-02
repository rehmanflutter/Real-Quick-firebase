import 'package:camera/camera.dart';
import 'package:e_learning/Controller/HomeController/video_record_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  final VideoCameraController controller = Get.put(VideoCameraController());

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    WidgetsBinding.instance.addObserver(this);
    controller.initializeCamera();
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    WidgetsBinding.instance.removeObserver(this);
    controller.disposeCamera();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cam = controller.cameraController;
    if (cam == null || !cam.value.isInitialized) return;

    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
        controller.disposeCamera();
        break;
      case AppLifecycleState.resumed:
        controller.initializeCamera();
        break;
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() {
        if (!controller.isInitialized.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(color: Colors.white),
                const SizedBox(height: 24),
                Text(
                  controller.recordedVideoPath.value.isNotEmpty
                      ? 'Opening preview...'
                      : 'Initializing camera...',
                  style: TextStyle(color: Colors.white.withOpacity(0.9)),
                ),
              ],
            ),
          );
        }

        final size = MediaQuery.of(context).size;
        final cam = controller.cameraController!;
        final aspectRatio = cam.value.aspectRatio;

        return Stack(
          fit: StackFit.expand,
          children: [
            _buildCameraPreview(size, aspectRatio),
            _buildOverlays(),
            _buildTopBar(),
            if (controller.isRecording.value) _buildRecordingIndicator(),
            _buildBottomControls(),
          ],
        );
      }),
    );
  }

  Widget _buildCameraPreview(Size size, double aspectRatio) {
    final cam = controller.cameraController;
    if (cam == null || !cam.value.isInitialized) {
      return const SizedBox.expand();
    }

    // BoxFit.contain = full frame visible, no zoom/crop - face stays in frame
    // aspectRatio is width/height, so height = width / aspectRatio
    return 
     SizedBox(
                width: size.width,
                height: size.height,
                child: FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: size.width,
                    height: size.width * controller.cameraController!.value.aspectRatio,
                    child: CameraPreview(controller.cameraController!),
                  ),
                ),
              );
    // SizedBox.expand(
    //   child: FittedBox(
    //     fit: BoxFit.contain,
    //     alignment: Alignment.center,
    //     child: SizedBox(
    //       width: size.width,
    //       height: size.width / aspectRatio,
          // child: CameraPreview(cam),
    //     ),
    //   ),
    // );
  }

  Widget _buildOverlays() {
    return IgnorePointer(
      child: Column(
        children: [
          Container(
            height: 140,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          const Spacer(),
          Container(
            height: 220,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.5),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildIconButton(
                icon: Icons.close,
                onTap: () => Navigator.of(context).pop(),
              ),
              _buildIconButton(
                icon: Icons.flip_camera_ios,
                onTap: controller.isRecording.value
                    ? null
                    : () => controller.switchCamera(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.black.withOpacity(0.4),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Icon(icon, color: Colors.white, size: 26),
        ),
      ),
    );
  }

  Widget _buildRecordingIndicator() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 60,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.9),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'REC ${controller.formattedRecordingDuration}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: MediaQuery.of(context).padding.bottom + 40,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(),
          _buildRecordButton(),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildRecordButton() {
    return GestureDetector(
      onTap: () {
        if (controller.isRecording.value) {
          controller.stopRecording();
        } else {
          controller.startRecording();
        }
      },
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(controller.isRecording.value ? 18 : 12),
          child: Container(
            decoration: BoxDecoration(
              color: controller.isRecording.value ? Colors.red : Colors.white,
              shape: controller.isRecording.value
                  ? BoxShape.rectangle
                  : BoxShape.circle,
              borderRadius:
                  controller.isRecording.value ? BorderRadius.circular(12) : null,
            ),
          ),
        ),
      ),
    );
  }
}
