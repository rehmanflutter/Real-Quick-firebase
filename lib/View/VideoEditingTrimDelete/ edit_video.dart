import 'dart:io';
import 'package:e_learning/Controller/AudioController/audios_controller.dart';
import 'package:e_learning/Controller/HomeController/edit_video_page_controller.dart';
import 'package:e_learning/Routes/app_routes.dart';
import 'package:e_learning/View/Audio/audio_recode.dart';
import 'package:e_learning/View/VideoEditingTrimDelete/trim_video_screen.dart';
import 'package:e_learning/View/VideoEditingTrimDelete/widgets/deleted_bottom_sheet.dart';
import 'package:e_learning/View/VideoEditingTrimDelete/widgets/video_caption.dart';
import 'package:e_learning/core/Extension/extension.dart';
import 'package:e_learning/core/common/app_text.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/core/common/widgets/custamContainer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:video_player/video_player.dart';

class EditVideoPage extends StatefulWidget {
  EditVideoPage({super.key});

  @override
  State<EditVideoPage> createState() => _EditVideoPageState();
}

class _EditVideoPageState extends State<EditVideoPage> {
  final controller = Get.put(EditVideoPageController());
  final audioController = Get.put(AudiosController());

  VideoPlayerController? _videoController;
  String? _loadedPath;
  bool _autoPlayNext = false;
  @override
  void dispose() {
    _videoController?.removeListener(_onVideoPositionChanged);
    _videoController?.dispose();
    super.dispose();
  }

  String? _normalizePath(String? p) {
    if (p == null) return null;
    final path = p.startsWith('file://') ? p.replaceFirst('file://', '') : p;
    final file = File(path);
    return file.existsSync() ? file.absolute.path : null;
  }

  void _loadSelectedVideo([String? forcePath]) {
    final path = forcePath != null
        ? _normalizePath(forcePath)
        : _normalizePath(controller.selectedVideoPath);
    if (path == null) {
      _videoController?.removeListener(_onVideoPositionChanged);
      _videoController?.dispose();
      _videoController = null;
      _loadedPath = null;
      return;
    }
    if (_loadedPath == path) return;
    _videoController?.removeListener(_onVideoPositionChanged);
    _videoController?.dispose();
    _loadedPath = path;
    _videoController = VideoPlayerController.file(File(path));
    _videoController!
        .initialize()
        .then((_) async {
          if (!mounted) return;
          _videoController!.addListener(_onVideoPositionChanged);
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
          if (mounted) {
            _loadedPath = null;
            setState(() {});
            final msg = e?.toString() ?? 'Unknown error';
            Get.snackbar(
              'Failed to load video',
              msg,
              snackPosition: SnackPosition.BOTTOM,
              duration: Duration(seconds: 5),
            );
            debugPrint('Video load error: $e\n$stack');
          }
        });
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
    return Scaffold(
      backgroundColor: AppColors.black,
      body: Column(
        children: [
          7.h.height,

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: SvgPicture.asset(AppImages.backButtonwhite),
                ),
                Row(
                  children: [
                    SvgPicture.asset(AppImages.premiumBtn),
                    2.w.width,
                    CustomContainer(
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.videoExport);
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
              if (!_videoController!.value.isInitialized) {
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
                  Center(
                    child: AspectRatio(
                      aspectRatio: _videoController!.value.aspectRatio,
                      child: VideoPlayer(_videoController!),
                    ),
                  ),
                  _PlayPauseButton(videoController: _videoController!),
                ],
              );
            }),
          ),
        ],
      ),

      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(left: 2.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            2.h.height,
            SvgPicture.asset(AppImages.horizantalVideo),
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
                                  onTap: () =>
                                      controller.addMultipleVideosFromGallery(),
                                  child: CustomContainer(
                                    width: 10.w,
                                    height: 4.h,
                                    imageDecoration: DecorationImage(
                                      image: AssetImage(AppImages.add_caption),
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                );
                              }
                              final videoIndex = index - 1;
                              final isSelected =
                                  controller.selectedIndex.value == videoIndex;
                              return GestureDetector(
                                onTap: () => controller.selectVideo(videoIndex),
                                onLongPress: () =>
                                    _showVideoOptions(videoIndex),
                                child: Container(
                                  margin: EdgeInsets.only(right: 1.w),
                                  width: 10.w,
                                  height: 4.h,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primaryColor
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                  ),
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(2),
                                        child: CustomContainer(
                                          width: 10.w,
                                          height: 4.h,
                                          imageDecoration: DecorationImage(
                                            image: AssetImage(
                                              AppImages.add_caption,
                                            ),
                                            fit: BoxFit.fill,
                                          ),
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
                        // color: Colors.amber,
                        width: 90.w,
                        height: 4.h,
                        imageDecoration: DecorationImage(
                          image: AssetImage(AppImages.addAudio),
                          fit: BoxFit.fill,
                        ),
                      ),
                      1.h.height,
                      CustomContainer(
                        // color: Colors.amber,
                        width: 90.w,
                        height: 4.h,
                        imageDecoration: DecorationImage(
                          image: AssetImage(AppImages.add_caption),
                          fit: BoxFit.fill,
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
      ),
    );
  }

  void _onEditFeatureTap(String title, BuildContext context) {
    if (title == 'Trim') {
      if (controller.videoPaths.isEmpty) {
        Get.snackbar(
          'Select Video',
          'Add a video first to trim',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      final idx = controller.selectedIndex.value;
      if (idx < 0 || idx >= controller.videoPaths.length) {
        Get.snackbar(
          'Select Video',
          'Select a video from timeline to trim',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      final path = controller.videoPaths[idx];
      if (!File(path).existsSync()) {
        Get.snackbar(
          'Error',
          'Video file not found',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      Get.to(
        () => TrimVideoScreen(
          videoPath: path,
          videoIndex: idx,
          onTrimmed: (trimmedPath) {
            controller.replaceVideoAt(idx, trimmedPath);
          },
        ),
      )?.then((result) async {
        if (result != null && result is String && File(result).existsSync()) {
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
      if (controller.videoPaths.isEmpty) {
        Get.snackbar(
          'No Video',
          'Add a video first',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
      _showDeleteConfirmation(controller.selectedIndex.value);
    } else if (title == 'Import') {
      // controller.addMultipleVideosFromGallery();
      audioController.pickAudio();
    } else if (title == 'Captions') {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return VideoCaption();
        },
      );
    } else if (title == 'Record') {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => AudioRecorderBottomSheet(
          onConfirm: () => debugPrint('Recording confirmed'),
          onCancel: () => debugPrint('Recording cancelled'),
          onReset: () => debugPrint('Recording reset'),
        ),
      );
    } else {
      Get.snackbar(title, 'Coming soon', snackPosition: SnackPosition.BOTTOM);
    }
  }

  void _showVideoOptions(int index) {
    Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppColors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.content_cut, color: Colors.white),
              title: Text('Trim', style: TextStyle(color: Colors.white)),
              onTap: () {
                Get.back();
                if (index >= controller.videoPaths.length) return;
                final path = controller.videoPaths[index];
                if (!File(path).existsSync()) {
                  Get.snackbar(
                    'Error',
                    'Video file not found',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                  return;
                }
                controller.selectVideo(index);
                Get.to(
                  () => TrimVideoScreen(
                    videoPath: path,
                    videoIndex: index,
                    onTrimmed: (trimmedPath) {
                      controller.replaceVideoAt(index, trimmedPath);
                    },
                  ),
                )?.then((result) async {
                  if (result != null &&
                      result is String &&
                      File(result).existsSync()) {
                    controller.replaceVideoAt(index, result);
                    _loadedPath = null;
                    _autoPlayNext = true;
                    setState(() {});
                    await Future.delayed(const Duration(milliseconds: 1000));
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
                Get.back();
                _showDeleteConfirmation(index);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(int index) {
    Get.bottomSheet(
      DeleteConfirmationBottomSheet(
        onDelete: () {
          if (index >= 0 && index < controller.videoPaths.length) {
            controller.removeVideoAt(index);
            _loadSelectedVideo();
          }
        },
        onCancel: () {},
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

class _PlayPauseButton extends StatefulWidget {
  final VideoPlayerController videoController;

  const _PlayPauseButton({required this.videoController});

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
      onTap: () {
        if (isPlaying) {
          widget.videoController.pause();
        } else {
          widget.videoController.play();
        }
        setState(() {});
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
