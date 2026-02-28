import 'dart:io';
import 'package:e_learning/Controller/HomeController/history_controller.dart';
import 'package:e_learning/Routes/app_routes.dart';
import 'package:e_learning/View/Drafts/history_video_player.dart';
import 'package:e_learning/core/common/no_animation_route.dart';
import 'package:e_learning/core/Extension/extension.dart';
import 'package:e_learning/core/common/app_text.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/core/common/widgets/video_thumbnail_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// History page: no animation dependency, safe open to avoid LateInitializationError (_animation).
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  HistoryController? _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller ??= Get.isRegistered<HistoryController>()
          ? Get.find<HistoryController>()
          : Get.put(HistoryController(), permanent: true);
      _controller?.loadHistory();
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppImages.background),
            fit: BoxFit.cover,
          ),
        ),
        child: _controller == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
          children: [
            6.3.h.height,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: Colors.black12, width: 1.2),
                  color: Colors.white12,
                ),
                child: SizedBox(
                  width: 90.w,
                  height: 90.h,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5.w),
                    child: Column(
                      children: [
                        2.h.height,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(25),
                                  border: Border.all(color: Colors.black12, width: 1.2),
                                  color: Colors.white12,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Icon(
                                    Icons.arrow_back_ios_new,
                                    size: 4.w,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                            CustomTextWidget(
                              title: '  History',
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                            ),
                            SizedBox(width: 10.w),
                          ],
                        ),
                        2.h.height,

                        Expanded(
                          child: Obx(() {
                            final ctrl = _controller;
                            if (ctrl == null || ctrl.isLoading.value) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }
                            final list = ctrl.historyVideos;
                            if (list.isEmpty) {
                              return Center(
                                child: CustomTextWidget(
                                  title: 'No videos yet.\nExport a video to save it here.',
                                  color: AppColors.black54,
                                  fontSize: 16,
                                  textAlign: TextAlign.center,
                                ),
                              );
                            }
                            return RefreshIndicator(
                              onRefresh: () => ctrl.refresh(),
                              child: ListView.builder(
                              padding: EdgeInsets.all(0),
                              itemCount: list.length,
                              itemBuilder: (context, index) {
                                final video = list[index];
                                final videoPath = video.localPath;
                                final hasLocal = videoPath != null && videoPath.isNotEmpty && File(videoPath).existsSync();
                                final hasUrl = video.downloadUrl.isNotEmpty;
                                final canOpen = hasLocal || hasUrl;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: InkWell(
                                    onTap: canOpen
                                        ? () {
                                            if (hasLocal) {
                                              // Same as drafts: open in Edit Video page so user can edit (trim, captions, audio, etc.)
                                              Get.toNamed(
                                                AppRoutes.editVideoPage,
                                                arguments: videoPath,
                                              );
                                            } else {
                                              Navigator.of(context).push(
                                                NoAnimationPageRoute<void>(
                                                  settings: RouteSettings(arguments: null),
                                                  builder: (_) => HistoryVideoPlayer(
                                                    pathOrUrl: video.downloadUrl,
                                                    isNetworkUrl: true,
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        : () {
                                            debugPrint('[File not found] Video file may have been moved or deleted.');
                                          },
                                    borderRadius: BorderRadius.circular(8),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              Stack(
                                              children: [
                                                SizedBox(
                                                  width: 21.w,
                                                  height: 9.5.h,
                                                  child: VideoThumbnailImage(
                                                    imageUrl: video.thumbnailUrl,
                                                    videoPath: video.localPath,
                                                    width: 21.w,
                                                    height: 9.5.h,
                                                    fit: BoxFit.cover,
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                ),
                                                if (canOpen)
                                                  Positioned.fill(
                                                    child: Center(
                                                      child: Icon(
                                                        Icons.play_circle_fill,
                                                        color: Colors.white70,
                                                        size: 8.w,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            1.w.width,
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  CustomTextWidget(
                                                    title: video.title,
                                                    color: const Color(0xff272727),
                                                    maxLines: 1,
                                                  ),
                                                  CustomTextWidget(
                                                    title: video.dateFormatted,
                                                    color: AppColors.black54,
                                                    fontSize: 12,
                                                  ),
                                                  if (video.compositionSummary.isNotEmpty)
                                                    CustomTextWidget(
                                                      title: video.compositionSummary,
                                                      color: AppColors.black54,
                                                      fontSize: 11,
                                                      maxLines: 1,
                                                    ),
                                                  1.5.h.height,
                                                  CustomTextWidget(
                                                    title: video.durationFormatted.isNotEmpty
                                                        ? video.durationFormatted
                                                        : '--:--',
                                                    color: AppColors.black54,
                                                    fontSize: 12,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(top: 10),
                                            child: SvgPicture.asset(AppImages.line),
                                          ),
                                          3.h.height,
                                          CustomTextWidget(
                                            title: video.fileSizeFormatted,
                                            color: AppColors.black54,
                                            fontSize: 12,
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete_outline, size: 20),
                                            onPressed: () => ctrl.deleteFromHistory(video.id),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                );
                              },
                            ),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
