import 'dart:io';
import 'dart:typed_data';
import 'package:e_learning/Controller/HomeController/video_export_controller.dart';
import 'package:e_learning/core/Extension/extension.dart';
import 'package:e_learning/core/common/app_text.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/core/common/widgets/custamContainer.dart';
import 'package:e_learning/core/common/widgets/custom_Button.dart';
import 'package:e_learning/core/common/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/instance_manager.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

// Learning standards shown from VideoExportController.scormTypes (SCORM 1.2, 2004, AICC, xAPI, CMI5)

class VideoExport extends StatefulWidget {
  VideoExport({super.key});

  @override
  State<VideoExport> createState() => _VideoExportState();
}

class _VideoExportState extends State<VideoExport> {
  final controller = Get.put(VideoExportController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomContainer(
        height: double.infinity,
        width: double.infinity,
        imageDecoration: DecorationImage(
          image: AssetImage(AppImages.background),
          fit: BoxFit.cover,
        ),
        child: Padding(
          padding: EdgeInsets.only(left: 5.w, right: 5.w, top: 6.h),
          child: GlassContainer(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.5.h),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // _compositionHeader(),
                    2.h.height,
                    _filePreviewSection(context),
                    2.h.height,
                    _assetsInfoSection(),
                    2.h.height,
                    _learningStandardSection(),
                    2.h.height,
                    _emailSelectionSection(context),
                    2.h.height,
                    Obx(
                      () => controller.isExporting.value
                          ? Container(
                              width: 100.w,
                              padding: EdgeInsets.all(4.w),
                              decoration: BoxDecoration(
                                color: Colors.black26,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white12),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                AppColors.primaryColor,
                                              ),
                                        ),
                                      ),
                                      3.w.width,
                                      CustomTextWidget(
                                        title: 'Exporting...',
                                        fontSize: 15,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),
                                  1.5.h.height,
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: controller.exportProgress.value > 0
                                          ? controller.exportProgress.value
                                          : null,
                                      backgroundColor: Colors.grey.shade700,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primaryColor,
                                      ),
                                      minHeight: 6,
                                    ),
                                  ),
                                  if (controller.exportProgress.value > 0 &&
                                      controller.exportProgress.value < 1)
                                    Padding(
                                      padding: EdgeInsets.only(top: 0.5.h),
                                      child: CustomTextWidget(
                                        title:
                                            '${(controller.exportProgress.value * 100).round()}%',
                                        fontSize: 12,
                                        color: Colors.white70,
                                      ),
                                    ),
                                ],
                              ),
                            )
                          : IgnorePointer(
                              ignoring: !controller.canExport,
                              child: Opacity(
                                opacity: controller.canExport ? 1 : 0.5,
                                child: MainCustomButton(
                                  title: 'Export Video',
                                  onTap: () async {
                                    final savePath =
                                        controller.exportSavePath.value;
                                    final fileName = controller.exportFileName;
                                    final confirmed = await Get.dialog<bool>(
                                      AlertDialog(
                                        backgroundColor: AppColors.black,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        title: Row(
                                          children: [
                                            Icon(
                                              Icons.save_alt,
                                              color: AppColors.primaryColor,
                                            ),
                                            SizedBox(width: 2.w),
                                            Text(
                                              'Save Video?',
                                              style: TextStyle(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                        content: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Video + Audio + Captions will be combined and saved as:',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: Colors.white70,
                                              ),
                                            ),
                                            SizedBox(height: 1.h),
                                            Obx(
                                              () {
                                                final count = controller.selectedEmails
                                                    .where((i) =>
                                                        i >= 0 &&
                                                        i < controller.emailList.length)
                                                    .length;
                                                return Padding(
                                                  padding: EdgeInsets.only(bottom: 1.h),
                                                  child: Text(
                                                    count > 0
                                                        ? 'Download link will be sent to $count selected email(s).'
                                                        : 'Select at least one email above to receive the download link.',
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      color: count > 0
                                                          ? AppColors.primaryColor
                                                          : Colors.orange.shade200,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                            Container(
                                              padding: EdgeInsets.all(2.w),
                                              decoration: BoxDecoration(
                                                color: Colors.white10,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: SelectableText(
                                                fileName,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColors.primaryColor,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            SizedBox(height: 1.h),
                                            Text(
                                              'Save to:',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey,
                                              ),
                                            ),
                                            SizedBox(height: 0.5.h),
                                            SelectableText(
                                              savePath.isNotEmpty
                                                  ? savePath
                                                  : 'Documents/ElearningExports',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: Colors.white54,
                                              ),
                                            ),
                                          ],
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Get.back(result: false),
                                            child: Text(
                                              'Cancel',
                                              style: TextStyle(
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ),
                                          ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  AppColors.primaryColor,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                            ),
                                            onPressed: () =>
                                                Get.back(result: true),
                                            child: Text('Save'),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirmed == true) {
                                      final path = await controller
                                          .exportVideo();
                                      if (path != null && path.isNotEmpty) {
                                        Get.back();
                                      }
                                    }
                                  },
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= COMPOSITION HEADER (CapCut-style) =================
  Widget _compositionHeader() {
    final hasContent = controller.videoCount > 0;
    return Container(
      width: 100.w,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.video_library,
                color: AppColors.primaryColor,
                size: 22,
              ),
              2.w.width,
              CustomTextWidget(
                title: 'Export Composition',
                fontSize: 16,
                color: Colors.white,
              ),
            ],
          ),
          1.h.height,
          CustomTextWidget(
            title: hasContent
                ? 'Video + Audio + Captions will be combined into one file'
                : 'Add videos in Edit screen to export',
            fontSize: 12,
            color: Colors.white70,
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  // ================= FILE PREVIEW =================
  Widget _filePreviewSection(BuildContext context) {
    final hasVideo = controller.videoCount > 0;
    final firstVideoPath = controller.exportData?.videoPaths.firstOrNull;
    final fileName = controller.exportFileName;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(5.w),
              child: SizedBox(
                height: 15.h,
                width: 33.w,
                child:
                    hasVideo &&
                        firstVideoPath != null &&
                        File(firstVideoPath).existsSync()
                    ? _VideoThumbnailPreview(videoPath: firstVideoPath)
                    : Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          image: DecorationImage(
                            image: AssetImage(AppImages.imagedame),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
              ),
            ),
            if (hasVideo)
              Positioned(
                bottom: 8,
                right: 8,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: EdgeInsets.all(1.w),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: SvgPicture.asset(
                      AppImages.edit_2,
                      height: 3.h,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextWidget(title: fileName, fontSize: 14, maxLines: 2),
                Obx(
                  () => controller.exportSavePath.value.isNotEmpty
                      ? Padding(
                          padding: EdgeInsets.only(top: 0.5.h),
                          child: CustomTextWidget(
                            title:
                                'Save to: ${controller.exportSavePath.value}',
                            fontSize: 11,
                            color: Colors.grey,
                            maxLines: 2,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                if (!hasVideo)
                  Padding(
                    padding: EdgeInsets.only(top: 0.5.h),
                    child: CustomTextWidget(
                      title: 'Add videos in Edit screen',
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ================= ASSETS INFO =================
  Widget _assetsInfoSection() {
    return _outlinedContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CustomTextWidget(
            title:
                'All selected assets will be compiled into a single SCORM package.',
            fontSize: 16,
          ),
          1.h.height,
          _assetRow(AppImages.video, 'Video', controller.videoCount),
          _assetRow(AppImages.audiocontainer, 'Audio', controller.audioCount),
          _assetRow(AppImages.caption, 'Caption', controller.captionCount),
        ],
      ),
    );
  }

  Widget _assetRow(String icon, String title, int count) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.4.h),
      child: Row(
        children: [
          SvgPicture.asset(icon),
          2.w.width,
          Expanded(child: CustomTextWidget(title: title, fontSize: 16)),
          CustomTextWidget(
            title: count > 0 ? '$count' : '0',
            fontSize: 16,
            color: count > 0 ? AppColors.primaryColor : Colors.grey,
          ),
        ],
      ),
    );
  }

  // ================= LEARNING STANDARD =================
  Widget _learningStandardSection() {
    return _outlinedContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CustomTextWidget(
            title: 'Select learning standard',
            fontSize: 16,
          ),
          GridView.builder(
            padding: EdgeInsets.all(0),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: VideoExportController.scormTypes.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 3,
            ),
            itemBuilder: (_, index) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: _radioButton(index),
                title: CustomTextWidget(
                  title: VideoExportController.scormTypes[index],
                  fontSize: 16,
                ),
                subtitle: index == 0
                    ? const CustomTextWidget(
                        title: '(default)',
                        color: AppColors.black54,
                      )
                    : null,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _radioButton(int index) {
    return InkWell(
      onTap: () => controller.selectedStandard.value = index,
      child: Obx(
        () => Container(
          padding: EdgeInsets.all(1.w),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black12),
          ),
          child: Container(
            height: 5.w,
            width: 5.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: controller.selectedStandard.value == index
                  ? AppColors.primaryColor
                  : Colors.transparent,
            ),
          ),
        ),
      ),
    );
  }

  /// User's registered email + up to 5 additional; checkboxes designate recipients for SCORM link delivery.
  Widget _emailSelectionSection(BuildContext context) {
    return _outlinedContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CustomTextWidget(title: 'Select email', fontSize: 16),
          1.5.h.height,
          Obx(
            () => ListView.separated(
              padding: EdgeInsets.all(0),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.emailList.length,
              separatorBuilder: (_, __) => 1.h.height,
              itemBuilder: (_, index) {
                final email = controller.emailList[index];
                final isUser = index == 0;
                final isSelected = controller.selectedEmails.contains(index);
                return Row(
                  children: [
                    InkWell(
                      onTap: () {
                        controller.toggleEmail(index);
                        setState(() {});
                      },
                      child: SvgPicture.asset(
                        isSelected
                            ? AppImages.checkBox
                            : AppImages.empty_Checkbox,
                      ),
                    ),
                    3.w.width,
                    Expanded(
                      child: CustomTextWidget(
                        title: isUser ? '$email (registered)' : email,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                    if (!isUser)
                      IconButton(
                        icon: Icon(
                          Icons.close,
                          size: 20,
                          color: Colors.grey.shade600,
                        ),
                        onPressed: () => controller.removeEmailAt(index),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          2.h.height,
          if (controller.canAddMoreEmails)
            InkWell(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true, // 🔥 important
                  backgroundColor: Colors.white70,
                  builder: (context) {
                    return Padding(
                      padding: MediaQuery.of(context).viewInsets,
                      child: SingleChildScrollView(
                        child: Center(
                          child: Material(
                            color: Colors.transparent,
                            child: GlassContainer(
                              // width: 100.w,
                              // decoration: BoxDecoration(
                              //   color: AppColors.backgroundColor.withOpacity(0.9),
                              //   borderRadius: BorderRadius.circular(5.w),
                              // ),
                              color: Colors.white.withOpacity(0.4),
                              borderRadius: 4.w,
                              child: Padding(
                                padding: EdgeInsets.all(6.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    1.h.height,
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.info_outline,
                                          color: AppColors.primaryColor,
                                        ),
                                        2.w.width,
                                        CustomTextWidget(
                                          title: 'You can add maximum 5 emails',
                                          color: Colors.black45,
                                          fontSize: 16,
                                        ),
                                      ],
                                    ),
                                    2.h.height,
                                    const CustomTextWidget(
                                      title: 'Add another recipient email',
                                      color: Colors.black54,
                                      fontSize: 14,
                                    ),
                                    1.h.height,
                                    TextField(
                                      autofocus: true,
                                      controller: controller.emailController,
                                      cursorColor: AppColors.primaryColor,
                                      decoration: InputDecoration(
                                        hintText: 'write email',
                                        hintStyle: TextStyle(
                                          color: Colors.black,
                                          fontSize: 16,
                                        ),
                                        enabledBorder: UnderlineInputBorder(
                                          borderSide: BorderSide(
                                            color: Colors.grey,
                                            width: 1,
                                          ), // bottom border
                                        ),
                                        focusedBorder: UnderlineInputBorder(
                                          borderSide: BorderSide(
                                            color: AppColors.primaryColor,
                                            width: 2,
                                          ), // bottom border when focused
                                        ),
                                        fillColor: Colors.transparent,
                                        contentPadding: EdgeInsets.only(
                                          top: 1.h,
                                        ),
                                        suffixIconConstraints:
                                            const BoxConstraints(
                                              minHeight: 24,
                                              minWidth: 24,
                                            ),
                                      ),
                                    ),
                                    5.h.height,
                                    Row(
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: MainCustomButton(
                                            title: 'Cancel',
                                            backColour: Colors.transparent,
                                            textColor: Colors.grey,
                                            borderCol: Colors.grey,
                                            onTap: () {
                                              Navigator.pop(context);
                                            },
                                          ),
                                        ),
                                        5.w.width,
                                        Expanded(
                                          flex: 3,
                                          child: MainCustomButton(
                                            title: 'Confirm',
                                            onTap: () {
                                              if (controller
                                                      .emailController
                                                      .text
                                                      .trim()
                                                      .isNotEmpty &&
                                                  controller.canAddMoreEmails) {
                                                controller.addEmail(
                                                  controller
                                                      .emailController
                                                      .text,
                                                );
                                                controller.emailController
                                                    .clear();
                                              }
                                              Navigator.pop(context);
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              child: Center(
                child: Obx(
                  () => CustomTextWidget(
                    title: controller.emailList.length > 1
                        ? '+ ${controller.emailList.length - 1} more email'
                        : '+ Add email',
                    color: controller.emailList.length > 1
                        ? AppColors.primaryColor
                        : Colors.black,
                    fontSize: 16,
                  ),
                ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= COMMON CONTAINER =================
  Widget _outlinedContainer({required Widget child}) {
    return CustomContainer(
      width: 100.w,
      borders: true,
      borderCol: Colors.black12,
      circular: 4.w,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        child: child,
      ),
    );
  }
}

class _VideoThumbnailPreview extends StatefulWidget {
  final String videoPath;

  const _VideoThumbnailPreview({required this.videoPath});

  @override
  State<_VideoThumbnailPreview> createState() => _VideoThumbnailPreviewState();
}

class _VideoThumbnailPreviewState extends State<_VideoThumbnailPreview> {
  Uint8List? _thumbData;

  @override
  void initState() {
    super.initState();
    _loadThumb();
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
      if (mounted && data.isNotEmpty) {
        setState(() => _thumbData = data);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (_thumbData != null && _thumbData!.isNotEmpty) {
      return Image.memory(_thumbData!, fit: BoxFit.cover);
    }
    return Container(
      color: Colors.grey.shade300,
      child: Icon(Icons.videocam, color: Colors.grey.shade600, size: 32),
    );
  }
}
