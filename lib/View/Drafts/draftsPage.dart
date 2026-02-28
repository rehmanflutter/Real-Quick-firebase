import 'package:e_learning/Controller/HomeController/drafts_controller.dart';
import 'package:e_learning/Routes/app_routes.dart';
import 'package:e_learning/core/Extension/extension.dart';
import 'package:e_learning/core/common/app_text.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/core/common/widgets/video_thumbnail_image.dart';
import 'package:e_learning/core/common/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class DraftsPage extends StatelessWidget {
  DraftsPage({super.key});
  final controller = Get.put(DraftsController());

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.5.w),
          child: Center(
            child: GlassContainer(
              child: SizedBox(
                height: 84.h,
                width: 90.w,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 3.h),
                  child: Column(
                    children: [
                      Center(
                        child: CustomTextWidget(
                          title: 'Drafts',
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      3.h.height,
                      Expanded(
                        child: Obx(() {
                          if (controller.isLoading.value) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          final list = controller.draftsList;
                          if (list.isEmpty) {
                            return Center(
                              child: CustomTextWidget(
                                title: 'No drafts yet.\nStart editing a video and press back to save as draft.',
                                color: AppColors.black54,
                                fontSize: 14,
                                textAlign: TextAlign.center,
                              ),
                            );
                          }
                          return RefreshIndicator(
                            onRefresh: () => controller.refresh(),
                            child: ListView.builder(
                              padding: EdgeInsets.all(0),
                              itemCount: list.length,
                              itemBuilder: (context, index) {
                                final draft = list[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: InkWell(
                                    onTap: () {
                                      Get.toNamed(
                                        AppRoutes.editVideoPage,
                                        arguments: draft,
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(8),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Row(
                                            children: [
                                              SizedBox(
                                                width: 25.w,
                                                height: 9.h,
                                                child: VideoThumbnailImage(
                                                  thumbnailFilePath: draft.thumbnailPath,
                                                  videoPath: draft.videoPaths.isNotEmpty
                                                      ? draft.videoPaths.first
                                                      : null,
                                                  width: 25.w,
                                                  height: 9.h,
                                                  fit: BoxFit.cover,
                                                  borderRadius: BorderRadius.circular(11),
                                                ),
                                              ),
                                              2.w.width,
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    CustomTextWidget(
                                                      title: draft.title,
                                                      color: Color(0xff272727),
                                                      maxLines: 1,
                                                    ),
                                                    CustomTextWidget(
                                                      title: draft.dateFormatted,
                                                      color: AppColors.black54,
                                                      fontSize: 12,
                                                    ),
                                                    if (draft.compositionSummary.isNotEmpty)
                                                      CustomTextWidget(
                                                        title: draft.compositionSummary,
                                                        color: AppColors.black54,
                                                        fontSize: 11,
                                                        maxLines: 1,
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
                                              child: SvgPicture.asset(
                                                AppImages.line,
                                                color: AppColors.black54,
                                              ),
                                            ),
                                            2.h.height,
                                            IconButton(
                                              icon: const Icon(Icons.delete_outline, size: 20),
                                              onPressed: () => controller.deleteDraft(draft.id),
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
        ),
      ],
    );
  }
}
