import 'dart:io';
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:e_learning/Controller/HomeController/drafts_controller.dart';
import 'package:e_learning/Controller/HomeController/edit_video_page_controller.dart';
import 'package:e_learning/Model/caption_model.dart';
import 'package:e_learning/Model/draft_model.dart';
import 'package:e_learning/Model/export_data_model.dart';
import 'package:e_learning/Routes/app_routes.dart';
import 'package:e_learning/View/Audio/audio_recode.dart';
import 'package:e_learning/View/VideoEditingTrimDelete/trim_video_screen.dart';
import 'package:e_learning/View/VideoEditingTrimDelete/widgets/deleted_bottom_sheet.dart';
import 'package:e_learning/Controller/HomeController/video_caption_controller.dart';
import 'package:e_learning/View/VideoEditingTrimDelete/widgets/video_caption.dart';
import 'package:e_learning/core/Extension/extension.dart';
import 'package:e_learning/core/common/app_text.dart';
import 'package:e_learning/core/common/no_animation_route.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/core/common/widgets/custamContainer.dart';
import 'package:e_learning/core/common/widgets/video_thumbnail_image.dart';
import 'package:open_file/open_file.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:video_player/video_player.dart';

class EditVideoPage extends StatefulWidget {
  EditVideoPage({super.key});

  @override
  State<EditVideoPage> createState() => _EditVideoPageState();
}

class _EditVideoPageState extends State<EditVideoPage> {
  /// Created after first frame so route is installed (avoids LateInitializationError _animation).
  late final EditVideoPageController controller;

  VideoPlayerController? _videoController;
  AudioPlayer? _audioPlayer;
  String? _loadedPath;
  bool _autoPlayNext = false;
  bool _videoVisible = true;
  bool _buildContent = false;
  bool _videoLoadError = false;
  int _videoLoadRetryCount = 0;
  bool _useMediaKitFallback = false;
  Player? _mediaKitPlayer;
  VideoController? _mediaKitVideoController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Keep controller so data persists when navigating to Trim/Export and back, or when reopening edit.
      controller = Get.isRegistered<EditVideoPageController>()
          ? Get.find<EditVideoPageController>()
          : Get.put(EditVideoPageController(), permanent: true);
      Object? args =
          Get.arguments ?? ModalRoute.of(context)?.settings.arguments;
      if (args is DraftModel) {
        controller.loadFromDraft(args);
      } else if (args is String && args.toString().trim().isNotEmpty) {
        controller.loadVideoFromHistory(args.toString().trim());
      } else {
        controller.loadFromCameraSelection();
      }
      _loadedPath = null;
      if (mounted) setState(() => _buildContent = true);
    });
  }

  Future<void> _onBack(BuildContext context) async {
    final hasContent =
        controller.videoPaths.isNotEmpty ||
        controller.audioPaths.isNotEmpty ||
        controller.captionItems.isNotEmpty;
    if (!hasContent) {
      controller.clearAll();
      if (context.mounted) Navigator.pop(context);
      return;
    }
    // Show popup: Save as draft? Yes / No only
    if (!context.mounted) return;
    final save = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Save as draft?'),
        content: const Text(
          'Do you want to save this composition as a draft before leaving?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
    if (save == true) {
      final draftsCtrl = Get.isRegistered<DraftsController>()
          ? Get.find<DraftsController>()
          : Get.put(DraftsController(), permanent: true);
      final now = DateTime.now();
      final title =
          'Draft ${now.day.toString().padLeft(2, '0')}-${_month(now.month)}-${now.year} ${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      await draftsCtrl.saveDraftFromComposition(
        title: title,
        videoPaths: List.from(controller.videoPaths),
        audioPaths: List.from(controller.audioPaths),
        captionItems: List.from(controller.captionItems),
      );
    }
    controller.clearAll();
    if (context.mounted) Navigator.pop(context);
  }

  static String _month(int m) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[(m - 1).clamp(0, 11)];
  }

  /// Double-tap on caption: open caption sheet with text in text field; on tick = edit saved.
  void _onEditCaptionFromOverlay(int index) {
    if (index < 0 || index >= controller.captionItems.length) return;
    final caption = controller.captionItems[index];
    if (!Get.isRegistered<VideoCaptionController>()) {
      Get.put(VideoCaptionController(), permanent: true);
    }
    final captionCtrl = Get.find<VideoCaptionController>();
    captionCtrl.captionController.text = caption.text;
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => VideoCaption(
        videoPath: controller.selectedVideoPath,
        editCaption: caption,
        editCaptionIndex: index,
      ),
    ).then((result) {
      if (!mounted) return;
      if (result is EditCaptionResult) {
        controller.updateCaptionAt(result.editIndex, result.caption);
        setState(() {});
      }
    });
  }

  /// Apply current caption style (font, color, position, size, etc.) so auto captions match selected style on video.
  CaptionModel _applyCurrentCaptionStyle(CaptionModel caption) {
    if (!Get.isRegistered<VideoCaptionController>()) return caption;
    final style = Get.find<VideoCaptionController>();
    return caption.copyWith(
      fontFamily: style.selectedFontFamily,
      color: style.selectedColor.value,
      fontSize: style.textSize.value,
      fontWeight: style.selectedWeight.value,
      opacity: style.opacity.value,
      position: style.selectedPosition,
    );
  }

  /// Same font mapping as video caption overlay so timeline chips match video caption style.
  static TextStyle _captionFontStyle(String family) {
    switch (family) {
      case 'Poppins':
        return GoogleFonts.poppins();
      case 'Lato':
        return GoogleFonts.lato();
      case 'OpenSans':
        return GoogleFonts.openSans();
      case 'Oswald':
        return GoogleFonts.oswald();
      case 'PlayfairDisplay':
        return GoogleFonts.playfairDisplay();
      case 'BebasNeue':
        return GoogleFonts.bebasNeue();
      case 'Pacifico':
        return GoogleFonts.pacifico();
      case 'DancingScript':
        return GoogleFonts.dancingScript();
      case 'Montserrat':
        return GoogleFonts.montserrat();
      case 'Inter':
        return GoogleFonts.inter();
      case 'Nunito':
        return GoogleFonts.nunito();
      case 'Raleway':
        return GoogleFonts.raleway();
      case 'SourceSans3':
        return GoogleFonts.sourceSans3();
      case 'Merriweather':
        return GoogleFonts.merriweather();
      case 'LibreBaskerville':
        return GoogleFonts.libreBaskerville();
      case 'Quicksand':
        return GoogleFonts.quicksand();
      case 'Rubik':
        return GoogleFonts.rubik();
      case 'WorkSans':
        return GoogleFonts.workSans();
      case 'Ubuntu':
        return GoogleFonts.ubuntu();
      case 'PTSans':
        return GoogleFonts.ptSans();
      case 'Comfortaa':
        return GoogleFonts.comfortaa();
      case 'Exo2':
        return GoogleFonts.exo2();
      default:
        return GoogleFonts.roboto();
    }
  }

  @override
  void dispose() {
    _videoController?.removeListener(_onVideoPositionChanged);
    _videoController?.dispose();
    _disposeMediaKit();
    _audioPlayer?.dispose();
    super.dispose();
  }

  void _playSelectedAudio() {
    final path = controller.selectedAudioPath;
    if (path == null || !File(path).existsSync()) return;
    _videoController?.setVolume(0);
    _videoController?.play();
    _audioPlayer ??= AudioPlayer();
    _audioPlayer!.stop();
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _audioPlayer?.play(DeviceFileSource(path));
    });
    if (mounted) setState(() {});
  }

  void _stopAudio() {
    _audioPlayer?.stop();
  }

  void _stopVideoAndAudio() {
    _videoController?.pause();
    _videoController?.setVolume(1);
    _audioPlayer?.stop();
    if (mounted) setState(() {});
  }

  void _playOverlayWithVideo() {
    final path = controller.selectedAudioPath;
    _videoController?.setVolume(
      path != null && File(path).existsSync() ? 0 : 1,
    );
    _videoController?.play();
    if (path != null && File(path).existsSync()) {
      _audioPlayer ??= AudioPlayer();
      _audioPlayer!.stop();
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) _audioPlayer?.play(DeviceFileSource(path));
      });
    }
    if (mounted) setState(() {});
  }

  void _pauseOverlayWithVideo() {
    _audioPlayer?.stop();
    _videoController?.setVolume(1);
  }

  String? _normalizePath(String? p) {
    if (p == null) return null;
    final path = p.startsWith('file://') ? p.replaceFirst('file://', '') : p;
    final file = File(path);
    return file.existsSync() ? file.absolute.path : null;
  }

  void _loadSelectedVideo([String? forcePath, bool isRetry = false]) {
    final path = forcePath != null
        ? _normalizePath(forcePath)
        : _normalizePath(controller.selectedVideoPath);
    if (path == null) {
      _videoController?.removeListener(_onVideoPositionChanged);
      _videoController?.dispose();
      _videoController = null;
      _loadedPath = null;
      _videoLoadRetryCount = 0;
      return;
    }
    if (_loadedPath == path) return;
    _videoController?.removeListener(_onVideoPositionChanged);
    _videoController?.dispose();
    _disposeMediaKit();
    _useMediaKitFallback = false;
    _videoLoadError = false;
    if (!isRetry) _videoLoadRetryCount = 0;
    _loadedPath = path;
    _videoController = VideoPlayerController.file(File(path));
    _videoController!
        .initialize()
        .then((_) async {
          if (!mounted) return;
          _videoController!.addListener(_onVideoPositionChanged);
          _videoController!.setVolume(1);
          _videoController!.setLooping(false);
          final shouldAutoPlay = _autoPlayNext;
          if (_autoPlayNext) _autoPlayNext = false;
          setState(() {});
          if (shouldAutoPlay) {
            await Future.delayed(const Duration(milliseconds: 500));
            if (!mounted) return;
            if (_videoController?.value.isInitialized == true) {
              await _videoController!.play();
              if (mounted) setState(() {});
            }
          }
        })
        .catchError((e, stack) {
          if (!mounted) return;
          if (_videoLoadRetryCount < 1) {
            _videoLoadRetryCount++;
            _loadedPath = null;
            _videoController?.dispose();
            _videoController = null;
            final pathToRetry = path;
            Future.delayed(const Duration(milliseconds: 1500), () {
              if (mounted) _loadSelectedVideo(pathToRetry, true);
            });
          } else {
            _videoLoadError = true;
            setState(() {});
            _tryMediaKitFallback(path);
          }
          debugPrint('Video load error: $e\n$stack');
        });
  }

  void _disposeMediaKit() {
    _mediaKitVideoController = null;
    _mediaKitPlayer?.dispose();
    _mediaKitPlayer = null;
  }

  Future<void> _tryMediaKitFallback(String path) async {
    if (!File(path).existsSync()) return;
    try {
      MediaKit.ensureInitialized();
    } catch (_) {
      return;
    }
    try {
      _disposeMediaKit();
      _mediaKitPlayer = Player();
      await _mediaKitPlayer!.open(Media('file://$path'));
      _mediaKitVideoController = VideoController(_mediaKitPlayer!);
      if (!mounted) return;
      _videoLoadError = false;
      _useMediaKitFallback = true;
      setState(() {});
    } catch (_) {
      _disposeMediaKit();
    }
  }

  Widget _buildMediaKitVideoWidget(String path) {
    return CustomContainer(
      height: 54.h,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Video(
              controller: _mediaKitVideoController!,
              fit: BoxFit.contain,
              controls: (_) => const SizedBox.shrink(),
            ),
          ),
          Positioned(
            bottom: 1.h,
            right: 2.w,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      _useMediaKitFallback = false;
                      _videoLoadRetryCount = 0;
                      _loadedPath = null;
                      _disposeMediaKit();
                      _videoController?.dispose();
                      _videoController = null;
                    });
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => _loadSelectedVideo(),
                    );
                  },
                  icon: const Icon(Icons.refresh, color: Colors.white70, size: 20),
                  label: Text('Retry', style: TextStyle(color: Colors.white70, fontSize: 11.sp)),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final result = await OpenFile.open(path);
                    if (mounted && result.type != ResultType.done) {
                      Get.snackbar('Open', result.message, snackPosition: SnackPosition.BOTTOM);
                    }
                  },
                  icon: const Icon(Icons.open_in_new, color: Colors.white70, size: 20),
                  label: Text('Open in app', style: TextStyle(color: Colors.white70, fontSize: 11.sp)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoLoadErrorWidget(String path) {
    return CustomContainer(
      height: 54.h,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          VideoThumbnailImage(
            videoPath: path,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.contain,
          ),
          Container(
            color: Colors.black54,
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, color: Colors.white70, size: 48),
                SizedBox(height: 1.h),
                Text(
                  'Video playback unavailable',
                  style: TextStyle(color: Colors.white70, fontSize: 14.sp),
                  textAlign: TextAlign.center,
                ),
                Text(
                  'You can retry or open in another app',
                  style: TextStyle(color: Colors.white54, fontSize: 12.sp),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 2.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        setState(() {
                          _videoLoadError = false;
                          _videoLoadRetryCount = 0;
                          _loadedPath = null;
                          _videoController?.dispose();
                          _videoController = null;
                        });
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => _loadSelectedVideo(),
                        );
                      },
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      label: const Text('Retry', style: TextStyle(color: Colors.white)),
                    ),
                    SizedBox(width: 3.w),
                    TextButton.icon(
                      onPressed: () async {
                        final result = await OpenFile.open(path);
                        if (mounted && result.type != ResultType.done) {
                          Get.snackbar(
                            'Open',
                            result.message,
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        }
                      },
                      icon: const Icon(Icons.open_in_new, color: Colors.white),
                      label: const Text('Open in app', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _onVideoPositionChanged() {
    final vc = _videoController;
    if (vc == null || !vc.value.isInitialized) return;
    final position = vc.value.position;
    final duration = vc.value.duration;
    if (duration.inMilliseconds > 0 &&
        position.inMilliseconds >= duration.inMilliseconds - 500) {
      vc.removeListener(_onVideoPositionChanged);
      _playNextVideo();
    }
  }

  void _playNextVideo() {
    final nextIdx = controller.nextVideoIndex;
    if (nextIdx != null) {
      controller.selectVideo(nextIdx);
      _loadedPath = null;
      _autoPlayNext = true;
      _loadSelectedVideo();
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _onBack(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.black,
        body: _buildContent ? _buildEditBody() : _buildLoadingPlaceholder(),
        bottomNavigationBar: _buildContent ? _buildBottomBar() : null,
      ),
    );
  }

  Widget _buildLoadingPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 2.h),
          Text(
            'Loading...',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildEditBody() {
    return Column(
      children: [
        7.h.height,

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => _onBack(context),
                    child: SvgPicture.asset(AppImages.backButtonwhite),
                  ),
                  3.w.width,
                  // GestureDetector(
                  //   onTap: () => setState(() => _videoVisible = !_videoVisible),
                  //   child: Container(
                  //     padding: EdgeInsets.all(2.w),
                  //     decoration: BoxDecoration(
                  //       color: _videoVisible ? AppColors.primaryColor.withOpacity(0.3) : Colors.white24,
                  //       borderRadius: BorderRadius.circular(8),
                  //     ),
                  //     child: Icon(
                  //       _videoVisible ? Icons.mic : Icons.videocam,
                  //       color: Colors.white,
                  //       size: 22,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
              Row(
                children: [
                  SvgPicture.asset(AppImages.premiumBtn),
                  2.w.width,
                  CustomContainer(
                    onTap: () {
                      final exportData = ExportDataModel(
                        videoPaths: List.from(controller.videoPaths),
                        audioPaths: List.from(controller.audioPaths),
                        captionItems: List.from(controller.captionItems),
                      );
                      Get.toNamed(AppRoutes.videoExport, arguments: exportData);
                    },
                    width: 26.w,
                    height: 4.5.h,
                    circular: 30,
                    color: AppColors.primaryColor,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Icon(Icons.)
                        SvgPicture.asset(AppImages.exports),
                        CustomTextWidget(
                          title: '  Export',
                          color: AppColors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        2.h.height,
        Expanded(
          child: Obx(() {
            final path = controller.selectedVideoPath;
            if (path == null || controller.videoPaths.isEmpty) {
              return CustomContainer(
                height: 54.h,
                width: double.infinity,
                imageDecoration: DecorationImage(
                  image: AssetImage(AppImages.imagedame),
                  fit: BoxFit.cover,
                ),
              );
            }
            if (_loadedPath != path) {
              WidgetsBinding.instance.addPostFrameCallback(
                (_) => _loadSelectedVideo(),
              );
              return CustomContainer(
                height: 54.h,
                width: double.infinity,
                child: Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              );
            }
            if (_useMediaKitFallback && _mediaKitVideoController != null) {
              return _buildMediaKitVideoWidget(path);
            }
            if (!_videoController!.value.isInitialized) {
              if (_videoLoadError) {
                return _buildVideoLoadErrorWidget(path);
              }
              return CustomContainer(
                height: 54.h,
                width: double.infinity,
                child: Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              );
            }
            return Stack(
              alignment: Alignment.center,
              children: [
                if (_videoVisible)
                  Center(
                    child: ListenableBuilder(
                      listenable: _videoController!,
                      builder: (_, __) {
                        final ar = _videoController!.value.aspectRatio;
                        if (ar <= 0 || !ar.isFinite) {
                          return SizedBox(
                            width: double.infinity,
                            height: 54.h,
                            child: const Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            ),
                          );
                        }
                        return AspectRatio(
                          aspectRatio: ar,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              VideoPlayer(_videoController!),
                              ClipRect(
                                child: Obx(
                                  () => _CaptionOverlay(
                                    captions: List.from(
                                      controller.captionItems,
                                    ),
                                    videoController: _videoController!,
                                    onEditCaption: _onEditCaptionFromOverlay,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  )
                else
                  Center(
                    child: Container(
                      color: Colors.black,
                      width: double.infinity,
                      height: double.infinity,
                      child: const Center(
                        child: Icon(
                          Icons.videocam_off,
                          color: Colors.white54,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                _PlayPauseButton(
                  videoController: _videoController!,
                  onPlay: _playOverlayWithVideo,
                  onPause: _pauseOverlayWithVideo,
                ),
              ],
            );
          }),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Padding(
      padding: EdgeInsets.only(left: 2.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          2.h.height,
          GestureDetector(
            onTap: _stopVideoAndAudio,
            child: SvgPicture.asset(AppImages.horizantalVideo),
          ),
          2.h.height,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(AppImages.music),
              2.w.width,
              Container(
                width: 86.w,
                child: Column(
                  children: [
                    CustomContainer(
                      width: 90.w,
                      height: 4.h,
                      child: Obx(
                        () => ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.videoPaths.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return GestureDetector(
                                onTap: () async {
                                  await controller
                                      .addMultipleVideosFromGallery();
                                  if (mounted) setState(() {});
                                },
                                child: Container(
                                  width: 12.w,
                                  height: 4.h,
                                  margin: EdgeInsets.only(right: 1.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.orange.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Icon(Icons.add, color: Colors.white),
                                ),

                                //  Container(
                                //   // width: 10.w,
                                //   // height: 4.h,
                                //   child: SvgPicture.asset(
                                //     AppImages.addVideo,
                                //     fit: BoxFit.cover,
                                //     // width: 10.w,
                                //     // height: 4.h,
                                //   ),
                                // ),
                              );
                            }
                            final videoIndex = index - 1;
                            final isSelected =
                                controller.lastSelectedSection.value ==
                                    'video' &&
                                controller.selectedIndex.value == videoIndex;
                            return GestureDetector(
                              onTap: () {
                                controller.selectVideo(videoIndex);
                                _stopAudio();
                                setState(() {});
                              },
                              onLongPress: () => _showVideoOptions(videoIndex),
                              child: Container(
                                margin: EdgeInsets.only(right: 1.w),
                                width: 58.w,
                                height: 4.h,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(4),
                                  border: isSelected
                                      ? Border.all(
                                          color: AppColors.primaryColor,
                                          width: 2,
                                        )
                                      : null,
                                ),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(2),
                                      child: _VideoThumbnailTile(
                                        videoPath:
                                            controller.videoPaths[videoIndex],
                                      ),
                                    ),
                                    if (isSelected)
                                      Positioned(
                                        bottom: 2,
                                        right: 2,
                                        child: Container(
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryColor,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 1,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    1.h.height,
                    CustomContainer(
                      width: 90.w,
                      height: 4.h,
                      imageDecoration: DecorationImage(
                        image: AssetImage(AppImages.addAudio),
                        fit: BoxFit.fill,
                      ),
                      child: Obx(
                        () => ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.audioPaths.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return GestureDetector(
                                onTap: () => _showAddAudioOptions(context),
                                child: Container(
                                  width: 12.w,
                                  height: 4.h,
                                  margin: EdgeInsets.only(right: 1.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.orange.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Icon(Icons.add, color: Colors.white),
                                ),
                              );
                            }
                            final audioIndex = index - 1;
                            final isSelected =
                                controller.lastSelectedSection.value ==
                                    'audio' &&
                                controller.selectedAudioIndex.value ==
                                    audioIndex;
                            return GestureDetector(
                              onTap: () {
                                controller.selectAudio(audioIndex);
                                _playSelectedAudio();
                                setState(() {});
                              },
                              onLongPress: () => _showAudioOptions(audioIndex),
                              child: Container(
                                margin: EdgeInsets.only(right: 1.w),
                                width: 58.w,
                                height: 4.h,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2D2D2D),
                                  borderRadius: BorderRadius.circular(4),
                                  border: isSelected
                                      ? Border.all(
                                          color: AppColors.primaryColor,
                                          width: 2,
                                        )
                                      : null,
                                ),
                                child: Stack(
                                  children: [
                                    _AudioWaveformPreview(),
                                    if (isSelected)
                                      Positioned(
                                        bottom: 2,
                                        right: 2,
                                        child: Container(
                                          width: 6,
                                          height: 6,
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryColor,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: Colors.white,
                                              width: 1,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    1.h.height,
                    CustomContainer(
                      width: 90.w,
                      height: 4.h,
                      imageDecoration: DecorationImage(
                        image: AssetImage(AppImages.add_caption),
                        fit: BoxFit.fill,
                      ),
                      child: Obx(
                        () => ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: controller.captionItems.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return GestureDetector(
                                onTap: () => _showAddCaption(context),
                                child: Container(
                                  width: 12.w,
                                  height: 4.h,
                                  margin: EdgeInsets.only(right: 1.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.orange.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Icon(Icons.add, color: Colors.white),
                                ),
                              );
                            }
                            final captionIndex = index - 1;
                            final isSelected =
                                controller.lastSelectedSection.value ==
                                    'caption' &&
                                controller.selectedCaptionIndex.value ==
                                    captionIndex;
                            final cap = controller.captionItems[captionIndex];
                            return GestureDetector(
                              onTap: () {
                                controller.selectCaption(captionIndex);
                                setState(() {});
                              },
                              onLongPress: () =>
                                  _showCaptionOptions(captionIndex),
                              child: Container(
                                margin: EdgeInsets.only(right: 1.w),
                                width: 58.w,
                                height: 4.h,
                                padding: EdgeInsets.symmetric(horizontal: 2.w),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2D2D2D),
                                  borderRadius: BorderRadius.circular(4),
                                  border: isSelected
                                      ? Border.all(
                                          color: AppColors.primaryColor,
                                          width: 2,
                                        )
                                      : null,
                                ),
                                child: Center(
                                  child: Builder(
                                    builder: (_) {
                                      final fontStyle = _captionFontStyle(
                                        cap.fontFamily,
                                      );
                                      final baseStyle = TextStyle(
                                        color: cap.color.withOpacity(
                                          cap.opacity,
                                        ),
                                        fontSize: 11,
                                        fontWeight: cap.fontWeight == 'Bold'
                                            ? FontWeight.bold
                                            : cap.fontWeight == 'Medium'
                                            ? FontWeight.w500
                                            : FontWeight.normal,
                                      );
                                      return Text(
                                        cap.text.length > 12
                                            ? '${cap.text.substring(0, 12)}…'
                                            : cap.text,
                                        style: fontStyle.merge(baseStyle),
                                        overflow: TextOverflow.ellipsis,
                                      );
                                    },
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          2.h.height,

          SizedBox(
            height: 4.5.h,
            child: ListView.builder(
              itemCount: controller.editFeature.length,
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final feature = controller.editFeature[index];
                return Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: CustomContainer(
                    onTap: () => _onEditFeatureTap(feature.title, context),
                    height: 5.h,
                    imageDecoration: DecorationImage(
                      image: AssetImage(AppImages.glassefect),
                      fit: BoxFit.fill,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            feature.image,
                            color: AppColors.white,
                          ),
                          2.w.width,
                          CustomTextWidget(
                            title: feature.title,
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          5.h.height,
        ],
      ),
    );
  }

  void _onEditFeatureTap(String title, BuildContext context) {
    if (title == 'Trim') {
      if (controller.videoPaths.isEmpty) {
        return;
      }
      final idx = controller.selectedIndex.value;
      if (idx < 0 || idx >= controller.videoPaths.length) {
        return;
      }
      final path = controller.videoPaths[idx];
      if (!File(path).existsSync()) {
        return;
      }
      Navigator.of(context)
          .push(
            NoAnimationPageRoute<String?>(
              settings: const RouteSettings(),
              builder: (_) => TrimVideoScreen(
                videoPath: path,
                videoIndex: idx,
                onTrimmed: (trimmedPath) {
                  controller.replaceVideoAt(idx, trimmedPath);
                },
              ),
            ),
          )
          .then((result) async {
            if (result != null && File(result).existsSync()) {
              controller.replaceVideoAt(idx, result);
              _loadedPath = null;
              _autoPlayNext = true;
              setState(() {});
              await Future.delayed(const Duration(milliseconds: 1000));
              if (!mounted) return;
              _loadSelectedVideo(result);
            }
          });
    } else if (title == 'Delete') {
      if (controller.lastSelectedSection.value == 'caption') {
        if (controller.captionItems.isEmpty) {
          return;
        }
        _showCaptionDeleteConfirmation(controller.selectedCaptionIndex.value);
      } else if (controller.lastSelectedSection.value == 'audio') {
        if (controller.audioPaths.isEmpty) {
          return;
        }
        _showAudioDeleteConfirmation(controller.selectedAudioIndex.value);
      } else {
        if (controller.videoPaths.isEmpty) {
          return;
        }
        _showDeleteConfirmation(controller.selectedIndex.value);
      }
    } else if (title == 'Import') {
      controller.addMultipleAudiosFromGallery();
    } else if (title == 'Audio') {
      _showAddAudioOptions(context);
    } else if (title == 'Captions') {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: false,
        builder: (context) =>
            VideoCaption(videoPath: controller.selectedVideoPath),
      ).then((result) {
        if (!mounted) return;
        if (result is CaptionModel) {
          controller.addCaption(result);
          setState(() {});
        } else if (result is List &&
            result.isNotEmpty &&
            result.first is CaptionModel) {
          for (final c in result.cast<CaptionModel>()) {
            controller.addCaption(_applyCurrentCaptionStyle(c));
          }
          setState(() {});
        }
      });
    } else if (title == 'Record') {
      _showAudioRecorder(context);
    } else if (title == 'AI voiceover') {
      Navigator.pushNamed(context, AppRoutes.aIVoiceover).then((result) {
        if (result != null && result is String && mounted) {
          controller.addAudio(result);
          setState(() {});
        }
      });
    }
  }

  void _showVideoOptions(int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (index > 0)
              ListTile(
                leading: Icon(Icons.arrow_back, color: Colors.white),
                title: Text('Move Left', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.moveVideoLeft(index);
                  setState(() {});
                },
              ),
            if (index < controller.videoPaths.length - 1)
              ListTile(
                leading: Icon(Icons.arrow_forward, color: Colors.white),
                title: Text(
                  'Move Right',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.moveVideoRight(index);
                  setState(() {});
                },
              ),
            ListTile(
              leading: Icon(Icons.content_cut, color: Colors.white),
              title: Text('Trim', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                if (index >= controller.videoPaths.length) return;
                final path = controller.videoPaths[index];
                if (!File(path).existsSync()) {
                  return;
                }
                controller.selectVideo(index);
                Navigator.of(context)
                    .push(
                      NoAnimationPageRoute<String?>(
                        settings: const RouteSettings(),
                        builder: (_) => TrimVideoScreen(
                          videoPath: path,
                          videoIndex: index,
                          onTrimmed: (trimmedPath) {
                            controller.replaceVideoAt(index, trimmedPath);
                          },
                        ),
                      ),
                    )
                    .then((result) async {
                      if (result != null && File(result).existsSync()) {
                        controller.replaceVideoAt(index, result);
                        _loadedPath = null;
                        _autoPlayNext = true;
                        setState(() {});
                        await Future.delayed(
                          const Duration(milliseconds: 1000),
                        );
                        if (!mounted) return;
                        _loadSelectedVideo(result);
                      }
                    });
              },
            ),
            ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: Text('Remove', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                _showDeleteConfirmation(index);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddAudioOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.mic, color: Colors.white),
              title: Text(
                'Record Audio',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(ctx);
                _showAudioRecorder(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.folder_open, color: Colors.white),
              title: Text(
                'Pick from Gallery',
                style: TextStyle(color: Colors.white),
              ),
              onTap: () async {
                Navigator.pop(ctx);
                await controller.addMultipleAudiosFromGallery();
                if (mounted) setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCaption(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) =>
          VideoCaption(videoPath: controller.selectedVideoPath),
    ).then((result) {
      if (!mounted) return;
      if (result is CaptionModel) {
        controller.addCaption(result);
        setState(() {});
      } else if (result is List &&
          result.isNotEmpty &&
          result.first is CaptionModel) {
        for (final c in result.cast<CaptionModel>()) {
          controller.addCaption(_applyCurrentCaptionStyle(c));
        }
        setState(() {});
      }
    });
  }

  void _showCaptionOptions(int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (index > 0)
              ListTile(
                leading: Icon(Icons.arrow_back, color: Colors.white),
                title: Text('Move Left', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.moveCaptionLeft(index);
                  setState(() {});
                },
              ),
            if (index < controller.captionItems.length - 1)
              ListTile(
                leading: Icon(Icons.arrow_forward, color: Colors.white),
                title: Text(
                  'Move Right',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.moveCaptionRight(index);
                  setState(() {});
                },
              ),
            ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: Text('Remove', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                _showCaptionDeleteConfirmation(index);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCaptionDeleteConfirmation(int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: false,
      backgroundColor: Colors.transparent,
      builder: (_) => DeleteConfirmationBottomSheet(
        onDelete: () {
          if (index >= 0 && index < controller.captionItems.length) {
            controller.removeCaptionAt(index);
            controller.lastSelectedSection.value = 'video';
            setState(() {});
          }
        },
        onCancel: () {},
      ),
    );
  }

  void _showAudioOptions(int index) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (index > 0)
              ListTile(
                leading: Icon(Icons.arrow_back, color: Colors.white),
                title: Text('Move Left', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.moveAudioLeft(index);
                  setState(() {});
                },
              ),
            if (index < controller.audioPaths.length - 1)
              ListTile(
                leading: Icon(Icons.arrow_forward, color: Colors.white),
                title: Text(
                  'Move Right',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  controller.moveAudioRight(index);
                  setState(() {});
                },
              ),
            ListTile(
              leading: Icon(Icons.delete, color: Colors.red),
              title: Text('Remove', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                _showAudioDeleteConfirmation(index);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAudioDeleteConfirmation(int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DeleteConfirmationBottomSheet(
        onDelete: () {
          if (index >= 0 && index < controller.audioPaths.length) {
            _stopAudio();
            controller.removeAudioAt(index);
            controller.lastSelectedSection.value = 'video';
            setState(() {});
          }
        },
        onCancel: () {},
      ),
    );
  }

  void _showAudioRecorder(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => AudioRecorderBottomSheet(
        onConfirm: (path) {
          if (path != null && path.isNotEmpty) {
            controller.addAudioFromRecording(path);
            if (mounted) setState(() {});
          } else {
            if (mounted) {}
          }
        },
        onCancel: () {},
        onReset: () {},
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _showDeleteConfirmation(int index) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DeleteConfirmationBottomSheet(
        onDelete: () {
          if (index >= 0 && index < controller.videoPaths.length) {
            controller.removeVideoAt(index);
            _loadSelectedVideo();
            setState(() {});
          }
        },
        onCancel: () {},
      ),
    );
  }
}

class _VideoThumbnailTile extends StatefulWidget {
  final String videoPath;

  const _VideoThumbnailTile({required this.videoPath});

  @override
  State<_VideoThumbnailTile> createState() => _VideoThumbnailTileState();
}

class _VideoThumbnailTileState extends State<_VideoThumbnailTile> {
  Uint8List? _thumbData;

  @override
  void initState() {
    super.initState();
    _loadThumb();
  }

  @override
  void didUpdateWidget(_VideoThumbnailTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoPath != widget.videoPath) _loadThumb();
  }

  Future<void> _loadThumb() async {
    if (widget.videoPath.isEmpty || !File(widget.videoPath).existsSync())
      return;
    try {
      final data = await VideoThumbnail.thumbnailData(
        video: widget.videoPath,
        maxWidth: 256,
        quality: 50,
        timeMs: 0,
      );
      if (mounted && data.isNotEmpty) setState(() => _thumbData = data);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_thumbData != null) {
      return Image.memory(_thumbData!, fit: BoxFit.cover);
    }
    return Container(
      color: Colors.grey.shade800,
      child: Icon(Icons.videocam, color: Colors.grey.shade600, size: 24),
    );
  }
}

class _AudioWaveformPreview extends StatelessWidget {
  // static final List<double> _heights = List.generate(
  //   12,
  //   (i) => 0.3 + (i % 5) * 0.15,
  // );

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 0.5),
      width: 100.w,
      height: 4.h,
      decoration: BoxDecoration(
        // color: AppColors.orange,
        image: DecorationImage(
          image: AssetImage(AppImages.ways),
          fit: BoxFit.cover,
        ),
        borderRadius: BorderRadius.circular(1),
      ),
    );

    // Center(
    //   child: Row(
    //     mainAxisAlignment: MainAxisAlignment.center,
    //     crossAxisAlignment: CrossAxisAlignment.center,
    //     children: List.generate(_heights.length, (i) {
    //       return Container(
    //         margin: EdgeInsets.symmetric(horizontal: 0.5),
    //         width: 1.5,
    //         height: 8 * _heights[i],
    //         decoration: BoxDecoration(
    //           color: AppColors.orange,
    //           image: DecorationImage(
    //             image: AssetImage(AppImages.ways),
    //             fit: BoxFit.cover,
    //           ),
    //           borderRadius: BorderRadius.circular(1),
    //         ),
    //       );
    //     }),
    //   ),
    // );
  }
}

class _PlayPauseButton extends StatefulWidget {
  final VideoPlayerController videoController;
  final VoidCallback? onPlay;
  final VoidCallback? onPause;

  const _PlayPauseButton({
    required this.videoController,
    this.onPlay,
    this.onPause,
  });

  @override
  State<_PlayPauseButton> createState() => _PlayPauseButtonState();
}

class _PlayPauseButtonState extends State<_PlayPauseButton> {
  @override
  void initState() {
    super.initState();
    widget.videoController.addListener(_listener);
  }

  @override
  void dispose() {
    widget.videoController.removeListener(_listener);
    super.dispose();
  }

  void _listener() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isPlaying = widget.videoController.value.isPlaying;
    return GestureDetector(
      onTap: () async {
        if (isPlaying) {
          await widget.videoController.pause();
          widget.onPause?.call();
        } else {
          widget.onPlay?.call();
          try {
            await widget.videoController.play();
          } catch (e) {
            debugPrint('Video play error: $e');
          }
        }
        if (mounted) setState(() {});
      },
      child: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: Colors.black45,
          shape: BoxShape.circle,
        ),
        child: Icon(
          isPlaying ? Icons.pause : Icons.play_arrow,
          color: Colors.white,
          size: 40,
        ),
      ),
    );
  }
}

/// Caption overlay: position, Google Fonts, video timing. Stays inside video (ClipRect).
/// Double-tap on a caption to edit.
class _CaptionOverlay extends StatelessWidget {
  final List<CaptionModel> captions;
  final VideoPlayerController videoController;
  final void Function(int index)? onEditCaption;

  const _CaptionOverlay({
    required this.captions,
    required this.videoController,
    this.onEditCaption,
  });

  TextStyle _fontStyle(String family) {
    switch (family) {
      case 'Poppins':
        return GoogleFonts.poppins();
      case 'Lato':
        return GoogleFonts.lato();
      case 'OpenSans':
        return GoogleFonts.openSans();
      case 'Oswald':
        return GoogleFonts.oswald();
      case 'PlayfairDisplay':
        return GoogleFonts.playfairDisplay();
      case 'BebasNeue':
        return GoogleFonts.bebasNeue();
      case 'Pacifico':
        return GoogleFonts.pacifico();
      case 'DancingScript':
        return GoogleFonts.dancingScript();
      case 'Montserrat':
        return GoogleFonts.montserrat();
      case 'Inter':
        return GoogleFonts.inter();
      case 'Nunito':
        return GoogleFonts.nunito();
      case 'Raleway':
        return GoogleFonts.raleway();
      case 'SourceSans3':
        return GoogleFonts.sourceSans3();
      case 'Merriweather':
        return GoogleFonts.merriweather();
      case 'LibreBaskerville':
        return GoogleFonts.libreBaskerville();
      case 'Quicksand':
        return GoogleFonts.quicksand();
      case 'Rubik':
        return GoogleFonts.rubik();
      case 'WorkSans':
        return GoogleFonts.workSans();
      case 'Ubuntu':
        return GoogleFonts.ubuntu();
      case 'PTSans':
        return GoogleFonts.ptSans();
      case 'Comfortaa':
        return GoogleFonts.comfortaa();
      case 'Exo2':
        return GoogleFonts.exo2();
      default:
        return GoogleFonts.roboto();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (captions.isEmpty) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: videoController,
      builder: (_, __) {
        final pos = videoController.value.position.inMilliseconds / 1000.0;
        final visibleWithIndex = <(CaptionModel, int)>[];
        for (var i = 0; i < captions.length; i++) {
          final c = captions[i];
          final s = c.startSeconds;
          final e = c.endSeconds;
          if (s == null || e == null) {
            visibleWithIndex.add((c, i));
          } else if (pos >= s && pos <= e) {
            visibleWithIndex.add((c, i));
          }
        }
        if (visibleWithIndex.isEmpty) return const SizedBox.shrink();

        return LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final maxH = constraints.maxHeight;
            return Stack(
              children: visibleWithIndex
                  .map((e) => _buildCaptionContent(
                        context,
                        e.$1,
                        e.$2,
                        maxWidth: maxW,
                        maxHeight: maxH,
                      ))
                  .toList(),
            );
          },
        );
      },
    );
  }

  Widget _buildCaptionContent(
    BuildContext context,
    CaptionModel caption,
    int index, {
    required double maxWidth,
    required double maxHeight,
  }) {
    final base = TextStyle(
      color: caption.color.withOpacity(caption.opacity),
      fontSize: caption.fontSize,
      fontWeight: caption.fontWeight == 'Bold'
          ? FontWeight.bold
          : caption.fontWeight == 'Medium'
          ? FontWeight.w500
          : FontWeight.normal,
      shadows: const [
        Shadow(color: Colors.black, offset: Offset(1, 1), blurRadius: 2),
      ],
    );
    final style = _fontStyle(caption.fontFamily).merge(base);
    final pos = caption.position;
    final double zoneFraction = pos == 'center' ? 0.85 : 0.35;
    final maxZoneHeight = maxHeight * zoneFraction;
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Center(
        child: Text(
          caption.text,
          style: style,
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
    final constrained = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        maxHeight: maxZoneHeight,
      ),
      child: ClipRect(
        child: content,
      ),
    );
    final interactive = onEditCaption != null
        ? GestureDetector(
            onDoubleTap: () => onEditCaption!(index),
            child: constrained,
          )
        : constrained;
    Widget positioned;
    if (pos == 'top') {
      positioned = Positioned(top: 0, left: 0, right: 0, child: interactive);
    } else if (pos == 'center') {
      positioned = Positioned.fill(child: Center(child: interactive));
    } else {
      positioned = Positioned(bottom: 0, left: 0, right: 0, child: interactive);
    }
    return positioned;
  }
}
