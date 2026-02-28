// import 'package:e_learning/Controller/AudioController/aI_voiceover_controller.dart';
// import 'package:e_learning/View/Audio/filter_sheet.dart';
// import 'package:e_learning/core/Extension/extension.dart';
// import 'package:e_learning/core/common/app_text.dart';
// import 'package:e_learning/core/common/utils/Themes/app_color.dart';
// import 'package:e_learning/core/common/utils/app_images.dart';
// import 'package:e_learning/core/common/widgets/custamContainer.dart';
// import 'package:e_learning/core/common/widgets/glass_container.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:get/get_core/src/get_main.dart';
// import 'package:get/get_instance/get_instance.dart';
// import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
// import 'package:responsive_sizer/responsive_sizer.dart';

// class AIVoiceover extends StatelessWidget {
//   AIVoiceover({super.key});

//   final controller = Get.put(AIVoiceoverController());

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       resizeToAvoidBottomInset: true,
//       backgroundColor: AppColors.black,
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 20),
//           child: Column(
//             children: [
//               6.h.height,
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   GestureDetector(
//                     onTap: () => Navigator.pop(context),
//                     child: GlassContainer(
//                       child: Padding(
//                         padding: EdgeInsets.all(10),
//                         child: Icon(
//                           Icons.arrow_back_ios_new,
//                           size: 18,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                   ),
//                   GlassContainer(
//                     child: Padding(
//                       padding: EdgeInsets.symmetric(
//                         horizontal: 15,
//                         vertical: 6,
//                       ),
//                       child: CustomTextWidget(
//                         title: 'Apply',
//                         color: Colors.white70,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               2.h.height,
//               Theme(
//                 data: Theme.of(context).copyWith(
//                   textSelectionTheme: TextSelectionThemeData(
//                     cursorColor: AppColors.primaryColor,
//                     selectionColor: AppColors.primaryColor.withOpacity(0.3),
//                     selectionHandleColor: AppColors.primaryColor.withOpacity(
//                       0.7,
//                     ),
//                   ),
//                 ),
//                 child: SizedBox(
//                   height: 50.h,
//                   child: TextField(
//                     controller: controller.textController,
//                     cursorColor: AppColors.primaryColor,
//                     style: TextStyle(fontSize: 16, color: Colors.white),
//                     maxLines: null, // important
//                     expands: true,
//                     textAlignVertical: TextAlignVertical.top,
//                     decoration: InputDecoration(
//                       contentPadding: EdgeInsets.all(4.w),
//                       filled: false,
//                       hintText: 'Add text for AI-voiceover',
//                       hintStyle: TextStyle(fontSize: 16, color: Colors.white70),

//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.all(Radius.circular(6.w)),
//                         borderSide: BorderSide(color: Colors.white70),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.all(Radius.circular(6.w)),
//                         borderSide: BorderSide(color: Colors.white70),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//               2.h.height,

//               SizedBox(
//                 height: 35.h,
//                 child: GlassContainer(
//                   color: Colors.black,
//                   child: Column(
//                     children: [
//                       // Header Row
//                       Padding(
//                         padding: EdgeInsets.only(
//                           top: 2.h,
//                           left: 4.w,
//                           right: 4.w,
//                         ),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             CustomTextWidget(
//                               title: 'AI-Artist',
//                               fontSize: 20,
//                               fontWeight: FontWeight.w500,
//                               color: Colors.white,
//                             ),
//                             Row(
//                               children: [
//                                 InkWell(
//                                   onTap: () {
//                                     showModalBottomSheet(
//                                       context: context,
//                                       isScrollControlled: true,
//                                       backgroundColor: Colors.transparent,
//                                       builder: (context) {
//                                         return _artistBottomSheet(context);
//                                       },
//                                     );
//                                   },

//                                   child: CustomTextWidget(
//                                     title: 'View All',
//                                     color: Colors.white70,
//                                   ),
//                                 ),
//                                 Padding(
//                                   padding: const EdgeInsets.symmetric(
//                                     horizontal: 15,
//                                   ),
//                                   child: SvgPicture.asset(
//                                     AppImages.verticalDivider,
//                                   ),
//                                 ),
//                                 InkWell(
//                                   onTap: () => showFilterBottomSheet(),
//                                   child: SvgPicture.asset(
//                                     AppImages.voiceFilter,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),

//                       SizedBox(height: 10),

//                       Expanded(
//                         child: GridView.builder(
//                           padding: EdgeInsets.symmetric(
//                             horizontal: 4.w,
//                             vertical: 1.h,
//                           ),
//                           itemCount: 12,
//                           gridDelegate:
//                               SliverGridDelegateWithFixedCrossAxisCount(
//                                 crossAxisCount: 2,
//                                 crossAxisSpacing: 8.w,
//                                 mainAxisSpacing: 1.5.h,
//                                 childAspectRatio: 2.4,
//                               ),
//                           itemBuilder: (_, index) {
//                             return artistItem();
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _artistBottomSheet(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: GlassContainer(
//         color: Colors.transparent,
//         child: DraggableScrollableSheet(
//           initialChildSize: 0.85,
//           minChildSize: 0.6,
//           maxChildSize: 0.95,
//           expand: false,
//           builder: (context, scrollController) {
//             return Container(
//               decoration: BoxDecoration(
//                 // color: AppColors.black,
//                 borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
//               ),
//               child: Column(
//                 children: [
//                   Padding(
//                     padding: EdgeInsets.only(left: 4.w, right: 4.w, top: 2.h),
//                     child: Row(
//                       children: [
//                         Expanded(
//                           child: Theme(
//                             data: Theme.of(context).copyWith(
//                               textSelectionTheme: TextSelectionThemeData(
//                                 cursorColor: AppColors.primaryColor,
//                                 selectionColor: AppColors.primaryColor
//                                     .withOpacity(0.3),
//                                 selectionHandleColor: AppColors.primaryColor,
//                               ),
//                             ),
//                             child: TextField(
//                               // controller: controller,
//                               cursorColor: AppColors.primaryColor,
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 color: Colors.white,
//                                 fontFamily: 'nunito',
//                                 fontWeight: FontWeight.w500,
//                               ),
//                               decoration: InputDecoration(
//                                 enabledBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(4.w),
//                                   borderSide: const BorderSide(
//                                     color: Colors.white70,
//                                   ),
//                                 ),
//                                 focusedBorder: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(4.w),
//                                   borderSide: const BorderSide(
//                                     color: Colors.white70,
//                                   ),
//                                 ),
//                                 filled: true,
//                                 fillColor: Colors.transparent,
//                                 hintText: 'Find AI-agent',
//                                 hintStyle: TextStyle(
//                                   color: Colors.white70,
//                                   fontSize: 16,
//                                   fontFamily: 'nunito',
//                                   fontWeight: FontWeight.w500,
//                                 ),
//                                 prefixIcon: SizedBox(
//                                   width: 8.w,
//                                   child: Center(
//                                     child: SvgPicture.asset(
//                                       AppImages.searchIcon,
//                                       width: 3.3.w,
//                                       height: 2.2.h,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         // Expanded(
//                         //   child: CaptionTextField(
//                         //     hintText: 'Find AI-agent',
//                         //     prefixIcon: AppImages.searchIcon,
//                         //   ),
//                         // ),
//                         4.w.width,
//                         InkWell(
//                           onTap: () => showFilterBottomSheet(),
//                           child: SvgPicture.asset(AppImages.voiceFilter),
//                         ),
//                       ],
//                     ),
//                   ),
//                   SizedBox(height: 2.h),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                     child: CustomContainer(
//                       width: double.infinity,
//                       height: 5.h,
//                       color: Colors.transparent,
//                       child: ListView.separated(
//                         padding: EdgeInsets.symmetric(horizontal: 0.w),
//                         scrollDirection: Axis.horizontal,
//                         shrinkWrap: true,
//                         separatorBuilder: (context, index) => 3.w.width,
//                         itemCount: controller.voiceList.length,
//                         itemBuilder: (context, index) {
//                           return InkWell(
//                             onTap: () {
//                               controller.selectedVoices.value = index;
//                             },
//                             child: Obx(
//                               () => Center(
//                                 child: Column(
//                                   children: [
//                                     0.8.h.height,
//                                     CustomTextWidget(
//                                       title: controller.voiceList[index],
//                                       fontSize: 16,
//                                       color:
//                                           controller.selectedVoices.value ==
//                                               index
//                                           ? AppColors.primaryColor
//                                           : AppColors.white,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                     0.8.h.height, // optional spacing
//                                     Container(
//                                       height: 2, // thickness of the divider
//                                       width: 30, // optional width
//                                       color:
//                                           controller.selectedVoices.value ==
//                                               index
//                                           ? AppColors.primaryColor
//                                           : Colors
//                                                 .transparent, // highlight selected
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                   ),
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       InkWell(
//                         onTap: () {},
//                         child: CustomContainer(
//                           borderCol: Colors.white70,
//                           borders: true,
//                           circular: 20,
//                           width: 16.w,
//                           height: 3.5.h,
//                           child: CustomTextWidget(
//                             title: 'Apply',
//                             color: Colors.white70,
//                           ),
//                         ),
//                       ),
//                       4.w.width,
//                     ],
//                   ),

//                   SizedBox(height: 1.h),

//                   /// FULL GRID LIST
//                   Expanded(
//                     child: GridView.builder(
//                       controller: scrollController,
//                       padding: EdgeInsets.symmetric(horizontal: 5.w),
//                       itemCount: 30, // full list
//                       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                         crossAxisCount: 2,
//                         crossAxisSpacing: 8.w,
//                         mainAxisSpacing: 1.5.h,
//                         childAspectRatio: 2.4,
//                       ),
//                       itemBuilder: (_, index) {
//                         return artistItem();
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget artistItem() {
//     return SizedBox(
//       width: 45.w,
//       child: Row(
//         children: [
//           Stack(
//             children: [
//               Container(
//                 height: 7.5.h,
//                 width: 15.w,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(3.w),
//                   image: DecorationImage(
//                     image: AssetImage(AppImages.imagegirl),
//                     fit: BoxFit.cover,
//                   ),
//                 ),
//               ),
//               Positioned(
//                 top: 0,
//                 right: 0,
//                 child: SizedBox(
//                   width: 4.w,
//                   child: SvgPicture.asset(AppImages.diamond),
//                 ),
//               ),
//             ],
//           ),
//           SizedBox(width: 3.w),
//           Expanded(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 CustomTextWidget(
//                   title: 'Alex',
//                   color: Colors.white,
//                   maxLines: 1,
//                 ),
//                 SizedBox(height: 0.5.h),
//                 CustomTextWidget(
//                   title: 'Fantacy',
//                   color: Colors.white70,
//                   maxLines: 1,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

////////
///
///

import 'package:e_learning/Controller/AudioController/aI_voiceover_controller.dart';
import 'package:e_learning/View/Audio/filter_sheet.dart';
import 'package:e_learning/core/Extension/extension.dart';
import 'package:e_learning/core/common/app_text.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/core/common/widgets/custamContainer.dart';
import 'package:e_learning/core/common/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class AIVoiceover extends StatelessWidget {
  AIVoiceover({super.key});

  final controller = Get.put(AIVoiceoverController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.black,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              6.h.height,

              // ── Top Bar ───────────────────────────────────────______
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: GlassContainer(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () async {
                      final path = await controller.generateTTSAndSave();
                      if (path != null && context.mounted) {
                        Navigator.pop(context, path);
                      }
                    },
                    child: GlassContainer(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 6,
                        ),
                        child: CustomTextWidget(
                          title: 'Apply',
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              2.h.height,

              // ── Text Input ───────────────────────────────────────
              Theme(
                data: Theme.of(context).copyWith(
                  textSelectionTheme: TextSelectionThemeData(
                    cursorColor: AppColors.primaryColor,
                    selectionColor: AppColors.primaryColor.withOpacity(0.3),
                    selectionHandleColor: AppColors.primaryColor.withOpacity(
                      0.7,
                    ),
                  ),
                ),
                child: SizedBox(
                  height: 50.h,
                  child: TextField(
                    controller: controller.textController,
                    cursorColor: AppColors.primaryColor,
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.all(4.w),
                      filled: false,
                      hintText: 'Add text for AI-voiceover',
                      hintStyle: const TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(6.w)),
                        borderSide: const BorderSide(color: Colors.white70),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(6.w)),
                        borderSide: const BorderSide(color: Colors.white70),
                      ),
                    ),
                  ),
                ),
              ),
              2.h.height,

              // ── AI Artist Section ─────────────────────────────────
              SizedBox(
                height: 35.h,
                child: GlassContainer(
                  color: Colors.black,
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          top: 2.h,
                          left: 4.w,
                          right: 4.w,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CustomTextWidget(
                              title: 'AI-Artist',
                              fontSize: 20,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                            Row(
                              children: [
                                InkWell(
                                  onTap: () {
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) =>
                                          _artistBottomSheet(context),
                                    );
                                  },
                                  child: CustomTextWidget(
                                    title: 'View All',
                                    color: Colors.white70,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 15,
                                  ),
                                  child: SvgPicture.asset(
                                    AppImages.verticalDivider,
                                  ),
                                ),
                                InkWell(
                                  onTap: () => showFilterBottomSheet(),
                                  child: SvgPicture.asset(
                                    AppImages.voiceFilter,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      Expanded(
                        child: Obx(() {
                          if (controller.isLoading.value) {
                            return Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryColor,
                              ),
                            );
                          }
                          if (controller.errorMessage.isNotEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.wifi_off,
                                    color: Colors.white54,
                                    size: 36,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    controller.errorMessage.value,
                                    style: const TextStyle(
                                      color: Colors.redAccent,
                                      fontSize: 13,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton.icon(
                                    onPressed: controller.fetchVoices,
                                    icon: const Icon(Icons.refresh, size: 16),
                                    label: const Text('Retry'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          final voices = controller.displayVoices
                              .take(12)
                              .toList();
                          if (voices.isEmpty) {
                            return const Center(
                              child: Text(
                                'No voices found',
                                style: TextStyle(color: Colors.white70),
                              ),
                            );
                          }
                          return GridView.builder(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4.w,
                              vertical: 1.h,
                            ),
                            itemCount: voices.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8.w,
                                  mainAxisSpacing: 1.5.h,
                                  childAspectRatio: 2.4,
                                ),
                            itemBuilder: (_, index) =>
                                artistItem(voices[index], index),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Bottom Sheet ──────────────────────────────────────────────────
  Widget _artistBottomSheet(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassContainer(
        color: Colors.transparent,
        child: DraggableScrollableSheet(
          initialChildSize: 0.85,
          minChildSize: 0.6,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: 4.w, right: 4.w, top: 2.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: Theme(
                            data: Theme.of(context).copyWith(
                              textSelectionTheme: TextSelectionThemeData(
                                cursorColor: AppColors.primaryColor,
                                selectionColor: AppColors.primaryColor
                                    .withOpacity(0.3),
                                selectionHandleColor: AppColors.primaryColor,
                              ),
                            ),
                            child: TextField(
                              controller: controller.searchController,
                              onChanged: controller.searchVoices,
                              cursorColor: AppColors.primaryColor,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                fontFamily: 'nunito',
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(4.w),
                                  borderSide: const BorderSide(
                                    color: Colors.white70,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(4.w),
                                  borderSide: const BorderSide(
                                    color: Colors.white70,
                                  ),
                                ),
                                filled: true,
                                fillColor: Colors.transparent,
                                hintText: 'Find AI-agent',
                                hintStyle: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                  fontFamily: 'nunito',
                                  fontWeight: FontWeight.w500,
                                ),
                                prefixIcon: SizedBox(
                                  width: 8.w,
                                  child: Center(
                                    child: SvgPicture.asset(
                                      AppImages.searchIcon,
                                      width: 3.3.w,
                                      height: 2.2.h,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        4.w.width,
                        InkWell(
                          onTap: () => showFilterBottomSheet(),
                          child: SvgPicture.asset(AppImages.voiceFilter),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 2.h),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: CustomContainer(
                      width: double.infinity,
                      height: 5.h,
                      color: Colors.transparent,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        shrinkWrap: true,
                        separatorBuilder: (_, __) => 3.w.width,
                        itemCount: controller.voiceList.length,
                        itemBuilder: (context, index) {
                          return InkWell(
                            onTap: () => controller.filterVoices(index),
                            child: Obx(
                              () => Center(
                                child: Column(
                                  children: [
                                    0.8.h.height,
                                    CustomTextWidget(
                                      title: controller.voiceList[index],
                                      fontSize: 16,
                                      color:
                                          controller.selectedVoices.value ==
                                              index
                                          ? AppColors.primaryColor
                                          : AppColors.white,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    0.8.h.height,
                                    Container(
                                      height: 2,
                                      width: 30,
                                      color:
                                          controller.selectedVoices.value ==
                                              index
                                          ? AppColors.primaryColor
                                          : Colors.transparent,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        child: CustomContainer(
                          borderCol: Colors.white70,
                          borders: true,
                          circular: 20,
                          width: 16.w,
                          height: 3.5.h,
                          child: CustomTextWidget(
                            title: 'Apply',
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      4.w.width,
                    ],
                  ),
                  SizedBox(height: 1.h),

                  Expanded(
                    child: Obx(() {
                      if (controller.isLoading.value) {
                        return Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryColor,
                          ),
                        );
                      }
                      if (controller.errorMessage.isNotEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.wifi_off,
                                color: Colors.white54,
                                size: 40,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                controller.errorMessage.value,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 13,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton.icon(
                                onPressed: controller.fetchVoices,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      if (controller.displayVoices.isEmpty) {
                        return const Center(
                          child: Text(
                            'No voices found',
                            style: TextStyle(color: Colors.white70),
                          ),
                        );
                      }
                      return GridView.builder(
                        controller: scrollController,
                        padding: EdgeInsets.symmetric(horizontal: 5.w),
                        itemCount: controller.displayVoices.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 8.w,
                          mainAxisSpacing: 1.5.h,
                          childAspectRatio: 2.4,
                        ),
                        itemBuilder: (_, index) =>
                            artistItem(controller.displayVoices[index], index),
                      );
                    }),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget artistItem(VoiceModel voice, int index) {
    return Obx(() {
      final isSelected = controller.selectedVoiceIndex.value == index;
      final isLocked = controller.isVoiceLocked(index);
      final isThisPlaying =
          controller.playingVoiceId.value == voice.voiceId &&
          controller.isPlaying.value;
      final isThisBuffering =
          controller.playingVoiceId.value == voice.voiceId &&
          controller.isBuffering.value;

      return GestureDetector(
        // Card tap = SELECT (block if locked)
        onTap: () {
          if (controller.isVoiceLocked(index)) {
            debugPrint('[Premium] Upgrade to Premium to use this voice.');
            return;
          }
          controller.selectedVoiceIndex.value = index;
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(3.w),
            border: Border.all(
              color: isSelected ? AppColors.primaryColor : Colors.white12,
              width: isSelected ? 1.5 : 0.5,
            ),
            color: isSelected
                ? AppColors.primaryColor.withOpacity(0.08)
                : Colors.transparent,
          ),
          child: Row(
            children: [
              // ── Avatar Stack ───────────────────────────────
              Stack(
                children: [
                  // Gradient Avatar
                  Container(
                    height: 7.5.h,
                    width: 15.w,
                    decoration: BoxDecoration(
                      // color: Colors.amber,
                      borderRadius: BorderRadius.circular(3.w),
                      gradient: LinearGradient(
                        colors: _avatarColors(voice.name),
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        voice.name.isNotEmpty
                            ? voice.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  if (isLocked)
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.amber.shade700,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Icon(
                          Icons.lock,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ////
                  ///
                  ///
                  ///
                  ///
                  ///
                  // ✅ KEY FIX: Use Listener instead of GestureDetector
                  // This prevents parent GestureDetector from blocking the tap
                  Positioned(
                    bottom: 3,
                    right: 3,
                    child: Listener(
                      onPointerUp: (_) =>
                          controller.playVoicePreview(voice, voiceIndex: index),
                      child: Container(
                        width: 6.w,
                        height: 6.w,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.7),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isThisPlaying
                                ? AppColors.primaryColor
                                : Colors.white54,
                            width: 1,
                          ),
                        ),
                        child: isThisBuffering
                            ? Padding(
                                padding: const EdgeInsets.all(3),
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  color: AppColors.primaryColor,
                                ),
                              )
                            : Icon(
                                isThisPlaying ? Icons.pause : Icons.play_arrow,
                                color: isThisPlaying
                                    ? AppColors.primaryColor
                                    : Colors.white,
                                size: 14,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 3.w),

              // ── Name + Label ───────────────────────────────
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextWidget(
                      title: voice.name,
                      color: Colors.white,
                      maxLines: 1,
                    ),
                    SizedBox(height: 0.5.h),
                    Row(
                      children: [
                        if (isThisPlaying)
                          Padding(
                            padding: const EdgeInsets.only(right: 3),
                            child: Icon(
                              Icons.graphic_eq,
                              color: AppColors.primaryColor,
                              size: 13,
                            ),
                          ),
                        Expanded(
                          child: CustomTextWidget(
                            title: _voiceLabel(voice),
                            color: isThisPlaying
                                ? AppColors.primaryColor
                                : Colors.white70,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // ── Helpers ───────────────────────────────────────────────────────
  String _voiceLabel(VoiceModel voice) {
    if (voice.gender != null && voice.gender!.isNotEmpty) {
      final g = voice.gender![0].toUpperCase() + voice.gender!.substring(1);
      if (voice.accent != null && voice.accent!.isNotEmpty) {
        return '$g · ${voice.accent}';
      }
      return g;
    }
    if (voice.accent != null && voice.accent!.isNotEmpty) {
      return voice.accent!;
    }
    if (voice.category != null && voice.category!.isNotEmpty) {
      return voice.category!;
    }
    return 'AI Voice';
  }

  List<Color> _avatarColors(String name) {
    final gradients = [
      [const Color(0xFF6C63FF), const Color(0xFF3B82F6)],
      [const Color(0xFFEC4899), const Color(0xFFF97316)],
      [const Color(0xFF10B981), const Color(0xFF06B6D4)],
      [const Color(0xFFF59E0B), const Color(0xFFEF4444)],
      [const Color(0xFF8B5CF6), const Color(0xFFEC4899)],
    ];
    final idx = name.isNotEmpty ? name.codeUnitAt(0) % gradients.length : 0;
    return gradients[idx];
  }
}
