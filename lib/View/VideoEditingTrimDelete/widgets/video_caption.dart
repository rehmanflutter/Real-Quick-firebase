import 'dart:io';
import 'package:e_learning/Controller/AuthController/auth_controller.dart';
import 'package:e_learning/Controller/HomeController/edit_video_page_controller.dart';
import 'package:e_learning/Controller/HomeController/video_caption_controller.dart';
import 'package:e_learning/Model/caption_model.dart';
import 'package:e_learning/core/Service/whisper_service.dart';
import 'package:e_learning/Routes/app_routes.dart';
import 'package:e_learning/core/Extension/extension.dart';
import 'package:e_learning/core/common/app_text.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/core/common/widgets/caption_text_field.dart';
import 'package:e_learning/core/common/widgets/custamContainer.dart';
import 'package:e_learning/core/common/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

/// Result when editing existing caption: tick = update at [editIndex].
class EditCaptionResult {
  final int editIndex;
  final CaptionModel caption;
  EditCaptionResult(this.editIndex, this.caption);
}

class VideoCaption extends StatelessWidget {
  VideoCaption({super.key, this.videoPath, this.editCaption, this.editCaptionIndex});

  final String? videoPath;
  /// When set, caption text is shown in text field; on tick, return EditCaptionResult to update at [editCaptionIndex].
  final CaptionModel? editCaption;
  final int? editCaptionIndex;

  final controller = Get.put(VideoCaptionController());

  void _addCaptionAndClose(BuildContext context) {
    final text = controller.captionController.text.trim();
    if (text.isEmpty) return;
    if (editCaption != null && editCaptionIndex != null) {
      final updated = editCaption!.copyWith(text: text);
      controller.captionController.clear();
      Navigator.pop(context, EditCaptionResult(editCaptionIndex!, updated));
      return;
    }
    final fontFamily = controller.selectedFontFamily;
    final position = controller.selectedPosition;
    final caption = CaptionModel(
      text: text,
      fontFamily: fontFamily,
      color: controller.selectedColor.value,
      fontSize: controller.textSize.value,
      fontWeight: controller.selectedWeight.value,
      opacity: controller.opacity.value,
      position: position,
    );
    controller.captionController.clear();
    Navigator.pop(context, caption);
  }

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      color:Color.fromARGB(162, 61, 58, 58),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.w),
        child: Column(
          children: [
            CaptionTextField(
              controller: controller.captionController,
              hintText: editCaption != null ? 'Edit caption' : 'Write caption',
              fontSize: 20,
              textColor: AppColors.white,
              suffixIcon: AppImages.tick,
              onSuffixTap: () => _addCaptionAndClose(context),
            ),
            1.h.height,
            _AutoGenerateButton(
              videoPath: videoPath ??
                  (Get.isRegistered<EditVideoPageController>()
                      ? Get.find<EditVideoPageController>().selectedVideoPath
                      : null),
            ),
            1.5.h.height,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(),
                CustomContainer(
                  onTap: () {
                    Navigator.pushNamed(context, AppRoutes.editStyle);
                    // Navigator.push(
                    //   context,
                    //   MaterialPageRoute(
                    //     builder: (context) => EditStyle(),
                    //   ),
                    // );
                  },
                  circular: 3.w,
                  borderCol: Colors.white70,
                  borders: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 12,
                    ),
                    child: Row(
                      children: [
                        CustomTextWidget(
                          title: '+ Edit style',
                          fontSize: 16,
                          color: Colors.white,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Container(
                            height: 3.h,
                            width: 2,
                            color: Colors.white70,
                          ),
                        ),
                        SvgPicture.asset(AppImages.edit, height: 3.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            1.5.h.height,
            _positionSelector(),
            1.5.h.height,
            // CustomTextWidget(title: 'Font style', fontSize: 14, color: Colors.white70),
            0.5.h.height,
            Expanded(
              child: GridView.builder(
                itemCount: VideoCaptionController.fontItems.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8.w,
                  mainAxisSpacing: 1.5.h,
                  childAspectRatio: 1.3,
                ),
                itemBuilder: (context, index) {
                  return _FontStyleCard(index: index);
                },
              ),
            ),
          ],
        ),
      ),
    );

    // Scaffold(
    //   backgroundColor: Colors.white70,
    //   body: Center(
    //     child: ElevatedButton(
    //       onPressed: () {
    //         showModalBottomSheet(
    //           context: context,
    //           backgroundColor: Colors.transparent,
    //           builder: (context) {
    //             return    },
    //         );
    //       },
    //       child: Text('Edit Caption'),
    //     ),
    //   ),
  }

  static String _capitalize(String s) => s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1).toLowerCase()}';

  Widget _positionSelector() {
    return Row(
      children: [
        CustomTextWidget(title: 'Position', fontSize: 14, color: Colors.white70),
        3.w.width,
        Expanded(
          child: Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (int i = 0; i < VideoCaptionController.positionOptions.length; i++)
                  InkWell(
                    onTap: () => controller.selectedPositionIndex.value = i,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                      decoration: BoxDecoration(
                        color: controller.selectedPositionIndex.value == i
                            ? AppColors.primaryColor.withOpacity(0.3)
                            : Colors.white12,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: controller.selectedPositionIndex.value == i
                              ? AppColors.primaryColor
                              : Colors.white24,
                        ),
                      ),
                      child: CustomTextWidget(
                        title: _capitalize(VideoCaptionController.positionOptions[i]),
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FontStyleCard extends StatelessWidget {
  final int index;

  const _FontStyleCard({required this.index});

  TextStyle? _getGoogleFontStyle(String family) {
    switch (family) {
      case 'Roboto': return GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w600);
      case 'Poppins': return GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600);
      case 'Lato': return GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.w600);
      case 'OpenSans': return GoogleFonts.openSans(fontSize: 14, fontWeight: FontWeight.w600);
      case 'Oswald': return GoogleFonts.oswald(fontSize: 14, fontWeight: FontWeight.w600);
      case 'PlayfairDisplay': return GoogleFonts.playfairDisplay(fontSize: 14, fontWeight: FontWeight.w600);
      case 'Pacifico': return GoogleFonts.pacifico(fontSize: 14);
      case 'DancingScript': return GoogleFonts.dancingScript(fontSize: 14, fontWeight: FontWeight.w600);
      case 'BebasNeue': return GoogleFonts.bebasNeue(fontSize: 14);
      case 'Montserrat': return GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w600);
      default: return GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w600);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VideoCaptionController>();
    final item = VideoCaptionController.fontItems[index];
    final isPremium = item.isPremium;
    final isPremiumUser = Get.isRegistered<AuthController>()
        ? (Get.find<AuthController>().currentUser.value?.isPremium ?? false)
        : false;
    final locked = isPremium && !isPremiumUser;
    final style = _getGoogleFontStyle(item.family) ?? GoogleFonts.roboto(fontSize: 14);

    return Obx(
      () {
        final isSelected = controller.selectedFontIndex.value == index;
        return InkWell(
          onTap: () {
            if (locked) return;
            controller.selectedFontIndex.value = index;
          },
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryColor.withOpacity(0.2) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? AppColors.primaryColor : Colors.grey.shade300,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.all(2.w),
                  child: Text(
                    item.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: style.copyWith(
                      color: locked ? Colors.grey : (isSelected ? AppColors.primaryColor : Colors.black87),
                    ),
                  ),
                ),
                if (locked)
                  Positioned(
                    bottom: 0.5.h,
                    right: 2.w,
                    child: SvgPicture.asset(AppImages.diamond, height: 2.h),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AutoGenerateButton extends StatefulWidget {
  final String? videoPath;

  const _AutoGenerateButton({this.videoPath});

  @override
  State<_AutoGenerateButton> createState() => _AutoGenerateButtonState();
}

class _AutoGenerateButtonState extends State<_AutoGenerateButton> {
  bool _isLoading = false;

  Future<void> _autoGenerate() async {
    final path = widget.videoPath;
    if (path == null || path.isEmpty || !File(path).existsSync()) return;

    setState(() => _isLoading = true);
    try {
      final isPremium = Get.isRegistered<AuthController>()
          ? (Get.find<AuthController>().currentUser.value?.isPremium ?? false)
          : false;
      final captions = await WhisperService.transcribe(
        filePath: path,
        isPremium: isPremium,
      );
      if (mounted && captions.isNotEmpty) {
        Navigator.pop(context, captions);
      }
    } catch (e) {} finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomContainer(
      onTap: _isLoading ? null : _autoGenerate,
      color: Colors.blue.shade800.withOpacity(0.8),
      borderCol: Colors.blue.shade300,
      borders: true,
      circular: 12,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isLoading)
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            else
              Icon(Icons.auto_awesome, color: Colors.white, size: 20),
            SizedBox(width: 8),
            CustomTextWidget(
              title: _isLoading ? 'Generating...' : 'Auto Generate (Whisper)',
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ],
        ),
      ),
    );
  }
}
