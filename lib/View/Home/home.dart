import 'dart:io';
import 'package:e_learning/Controller/AuthController/auth_controller.dart';
import 'package:e_learning/Controller/HomeController/history_controller.dart';
import 'package:e_learning/Controller/HomeController/home_controller.dart';
import 'package:e_learning/Controller/HomeController/video_record_controller.dart';
import 'package:e_learning/Routes/app_routes.dart';
import 'package:e_learning/View/Drafts/history_video_player.dart';
import 'package:e_learning/View/Home/widgets/camera_screen.dart';
import 'package:e_learning/core/Extension/extension.dart';
import 'package:e_learning/core/common/app_text.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/core/common/widgets/custamContainer.dart';
import 'package:e_learning/core/common/widgets/video_thumbnail_image.dart';
import 'package:e_learning/core/common/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_instance/get_instance.dart';
import 'package:get/state_manager.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});
  final controller = Get.put(HomeController());
  final videoRecordController = Get.put(VideoCameraController());
  final AuthController authController = Get.isRegistered<AuthController>()
      ? Get.find<AuthController>()
      : Get.put(AuthController(), permanent: true);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.5.w),
      child: GlassContainer(
        child: SizedBox(
          height: 82.h,
          width: 90.w,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
            child: Column(
              children: [
                Row(
                  children: [
                    CustomContainer(
                      circular: 10,
                      borderCol: Colors.black12,
                      borders: true,
                      child:
                          //  Container(
                          //   width: 60.w,
                          //   child: Padding(
                          //     padding: const EdgeInsets.all(8.0),
                          //     child: Row(
                          //       children: [
                          //         CircleAvatar(
                          //           backgroundImage: AssetImage(
                          //             AppImages.profileimage,
                          //           ),
                          //         ),
                          //         2.w.width,
                          //         Column(
                          //           crossAxisAlignment: CrossAxisAlignment.start,
                          //           children: [
                          //             Row(
                          //               children: [
                          //                 CustomTextWidget(
                          //                   title: 'Hi John',
                          //                   fontWeight: FontWeight.w500,
                          //                 ),
                          //                 SvgPicture.asset(
                          //                   AppImages.diamond,
                          //                   height: 3.h,
                          //                 ),
                          //               ],
                          //             ),
                          //             CustomTextWidget(
                          //               title: 'Welcome Back Today',
                          //               color: AppColors.black54,
                          //             ),
                          //           ],
                          //         ),
                          //       ],
                          //     ),
                          //   ),
                          // ),
                          Obx(() {
                            final user = authController.currentUser.value;
                            // final firstName =
                            //     user?.name.split(' ').first ?? 'Guest';
                            final fullName = user?.name ?? 'Guest';
                            return Container(
                              width: 60.w,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  children: [
                                    // ── Profile Image ──
                                    CircleAvatar(
                                      radius: 25,
                                      backgroundColor: AppColors.primaryColor
                                          .withOpacity(0.2),
                                      backgroundImage:
                                          user?.profileImage != null &&
                                              user!.profileImage!.isNotEmpty
                                          ? NetworkImage(user.profileImage!)
                                          : AssetImage(AppImages.profileimage)
                                                as ImageProvider,
                                      child:
                                          user?.profileImage == null ||
                                              user!.profileImage!.isEmpty
                                          ? Icon(
                                              Icons.person,
                                              size: 30,
                                              color: AppColors.primaryColor,
                                            )
                                          : null,
                                    ),

                                    2.w.width,

                                    // ── User Info ──
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              // ── Name ──
                                              Flexible(
                                                child: CustomTextWidget(
                                                  maxLines: 1,
                                                  title: 'Hi $fullName',
                                                  fontWeight: FontWeight.w500,
                                                  fontSize: 16,
                                                ),
                                              ),

                                              // ── Premium Badge ──
                                              if (user?.isPremium == true)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        left: 4,
                                                      ),
                                                  child: SvgPicture.asset(
                                                    AppImages.diamond,
                                                    height: 3.h,
                                                  ),
                                                ),
                                            ],
                                          ),

                                          // ── Welcome Message ──
                                          CustomTextWidget(
                                            title: 'Welcome Back Today',
                                            color: AppColors.black54,
                                            fontSize: 12,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                    ),
                    10.w.width,
                  ],
                ),

                2.h.height,

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomContainer(
                      onTap: () {
                        videoRecordController.pickMultipleVideos(context);
                      },
                      circular: 18,
                      borderCol: Colors.black12,
                      borders: true,
                      child: Container(
                        width: 40.w,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Column(
                            children: [
                              SvgPicture.asset(AppImages.download),
                              1.5.h.height,
                              CustomTextWidget(
                                title: 'Import Video',
                                color: AppColors.black54,
                                fontWeight: FontWeight.w500,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    ////
                    ///
                    ///
                    CustomContainer(
                      onTap: () {
                        Get.to(() => const CameraScreen());
                      },
                      circular: 18,
                      borderCol: Colors.black12,
                      borders: true,
                      child: Container(
                        width: 40.w,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Column(
                            children: [
                              SvgPicture.asset(AppImages.camara),
                              1.5.h.height,
                              CustomTextWidget(
                                title: 'Camera',
                                color: AppColors.black54,
                                fontWeight: FontWeight.w500,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                2.h.height,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CustomTextWidget(
                      title: '  History',
                      fontWeight: FontWeight.w500,
                    ),
                    InkWell(
                      onTap: () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.historyPage),
                      child: CustomTextWidget(
                        title: 'View all ',
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ],
                ),
                2.h.height,

                Expanded(
                  child: Obx(() {
                    final historyCtrl = Get.isRegistered<HistoryController>()
                        ? Get.find<HistoryController>()
                        : Get.put(HistoryController(), permanent: true);
                    final list = historyCtrl.historyVideos.take(5).toList();
                    if (list.isEmpty) {
                      return Center(
                        child: CustomTextWidget(
                          title:
                              'No videos yet.\nExport a video to save it here.',
                          color: AppColors.black54,
                          fontSize: 12,
                          textAlign: TextAlign.center,
                        ),
                      );
                    }
                    return ListView.builder(
                      padding: EdgeInsets.all(0),
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final video = list[index];
                        final videoPath = video.localPath;
                        final hasLocal =
                            videoPath != null &&
                            videoPath.isNotEmpty &&
                            File(videoPath).existsSync();
                        final hasUrl = video.downloadUrl.isNotEmpty;
                        final canOpen = hasLocal || hasUrl;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            onTap: canOpen
                                ? () {
                                    if (hasLocal) {
                                      Navigator.of(context).pushNamed(
                                        AppRoutes.editVideoPage,
                                        arguments: videoPath,
                                      );
                                    } else {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => HistoryVideoPlayer(
                                            pathOrUrl: video.downloadUrl,
                                            isNetworkUrl: true,
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                : null,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 25.w,
                                      height: 11.h,
                                      child: VideoThumbnailImage(
                                        imageUrl: video.thumbnailUrl,
                                        videoPath: video.localPath,
                                        width: 25.w,
                                        height: 11.h,
                                        fit: BoxFit.cover,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    1.w.width,
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CustomTextWidget(
                                          title: video.title,
                                          color: Color(0xff272727),
                                          maxLines: 1,
                                        ),

                                        CustomTextWidget(
                                          title: video.dateFormatted,
                                          color: AppColors.black54,
                                          fontSize: 12,
                                        ),
                                        2.h.height,
                                        if (video.compositionSummary.isNotEmpty)
                                          CustomTextWidget(
                                            title: video.compositionSummary,
                                            color: AppColors.black54,
                                            fontSize: 11,
                                            maxLines: 1,
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: SvgPicture.asset(AppImages.line),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

////////////
// ///
// class CameraScreen extends StatefulWidget {
//   const CameraScreen({super.key});

//   @override
//   State<CameraScreen> createState() => _CameraScreenState();
// }

// class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
//   final VideoCameraController controller = Get.put(VideoCameraController());

//   @override
//   void initState() {
//     super.initState();
//     // Set to fullscreen
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
//     WidgetsBinding.instance.addObserver(this);
//     controller.initializeCamera();
//   }

//   @override
//   void dispose() {
//     // Restore system UI
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     final cameraController = controller.cameraController;

//     if (cameraController == null || !cameraController.value.isInitialized) {
//       return;
//     }

//     if (state == AppLifecycleState.inactive) {
//       cameraController.dispose();
//     } else if (state == AppLifecycleState.resumed) {
//       controller.initializeCamera();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Obx(
//         () {
//           if (!controller.isInitialized.value) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(color: Colors.white),
//                   SizedBox(height: 20),
//                   Text(
//                     'Initializing Camera...',
//                     style: TextStyle(color: Colors.white, fontSize: 16),
//                   ),
//                 ],
//               ),
//             );
//           }

//           // Get screen size
//           final size = MediaQuery.of(context).size;
//           final deviceRatio = size.width / size.height;

//           return Stack(
//             children: [
//               // Camera Preview - Full Screen with proper aspect ratio
//               SizedBox(
//                 width: size.width,
//                 height: size.height,
//                 child: FittedBox(
//                   fit: BoxFit.cover,
//                   child: SizedBox(
//                     width: size.width,
//                     height: size.width * controller.cameraController!.value.aspectRatio,
//                     child: CameraPreview(controller.cameraController!),
//                   ),
//                 ),
//               ),

//               // Top gradient overlay
//               Positioned(
//                 top: 0,
//                 left: 0,
//                 right: 0,
//                 child: Container(
//                   height: 120,
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       begin: Alignment.topCenter,
//                       end: Alignment.bottomCenter,
//                       colors: [
//                         Colors.black.withOpacity(0.6),
//                         Colors.transparent,
//                       ],
//                     ),
//                   ),
//                 ),
//               ),

//               // Bottom gradient overlay
//               Positioned(
//                 bottom: 0,
//                 left: 0,
//                 right: 0,
//                 child: Container(
//                   height: 200,
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       begin: Alignment.bottomCenter,
//                       end: Alignment.topCenter,
//                       colors: [
//                         Colors.black.withOpacity(0.6),
//                         Colors.transparent,
//                       ],
//                     ),
//                   ),
//                 ),
//               ),

//               // Close Button
//               Positioned(
//                 top: MediaQuery.of(context).padding.top + 10,
//                 left: 10,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.black.withOpacity(0.5),
//                     shape: BoxShape.circle,
//                   ),
//                   child: IconButton(
//                     icon: Icon(Icons.close, color: Colors.white, size: 28),
//                     onPressed: () => Get.back(),
//                   ),
//                 ),
//               ),

//               // Switch Camera Button
//               Positioned(
//                 top: MediaQuery.of(context).padding.top + 10,
//                 right: 10,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.black.withOpacity(0.5),
//                     shape: BoxShape.circle,
//                   ),
//                   child: IconButton(
//                     icon: Icon(Icons.flip_camera_ios, color: Colors.white, size: 28),
//                     onPressed: () => controller.switchCamera(),
//                   ),
//                 ),
//               ),

//               // Recording Indicator
//               if (controller.isRecording.value)
//                 Positioned(
//                   top: MediaQuery.of(context).padding.top + 80,
//                   left: 0,
//                   right: 0,
//                   child: Center(
//                     child: Container(
//                       padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                       decoration: BoxDecoration(
//                         color: Colors.red,
//                         borderRadius: BorderRadius.circular(25),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Container(
//                             width: 12,
//                             height: 12,
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               shape: BoxShape.circle,
//                             ),
//                           ),
//                           SizedBox(width: 10),
//                           Text(
//                             'REC',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                               letterSpacing: 1,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),

//               // Record Button
//               Positioned(
//                 bottom: 50,
//                 left: 0,
//                 right: 0,
//                 child: Center(
//                   child: GestureDetector(
//                     onTap: () {
//                       if (controller.isRecording.value) {
//                         controller.stopRecording();
//                       } else {
//                         controller.startRecording();
//                       }
//                     },
//                     child: Container(
//                       width: 85,
//                       height: 85,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         border: Border.all(color: Colors.white, width: 6),
//                       ),
//                       child: Padding(
//                         padding: EdgeInsets.all(7),
//                         child: Container(
//                           decoration: BoxDecoration(
//                             color: controller.isRecording.value
//                                 ? Colors.red
//                                 : Colors.white,
//                             shape: controller.isRecording.value
//                                 ? BoxShape.rectangle
//                                 : BoxShape.circle,
//                             borderRadius: controller.isRecording.value
//                                 ? BorderRadius.circular(10)
//                                 : null,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }



// import 'package:e_learning/Controller/AuthController/auth_controller.dart';
// import 'package:e_learning/core/Extension/extension.dart';
// import 'package:e_learning/core/common/app_text.dart';
// import 'package:e_learning/core/common/utils/Themes/app_color.dart';
// import 'package:e_learning/core/common/utils/app_images.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'package:responsive_sizer/responsive_sizer.dart';

// class HomeScreen extends StatelessWidget {
//   const HomeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     // ✅ Get AuthController
//     final AuthController authController = Get.find<AuthController>();

//     return Scaffold(
//       body: Column(
//         children: [
//           // ✅ User Profile Section
//           Obx(
//             () {
//               final user = authController.currentUser.value;
//               final firstName = user?.name.split(' ').first ?? 'Guest';

//               return Container(
//                 width: 60.w,
//                 child: Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: Row(
//                     children: [
//                       // ── Profile Image ──
//                       CircleAvatar(
//                         radius: 25,
//                         backgroundColor: AppColors.primaryColor.withOpacity(0.2),
//                         backgroundImage: user?.profileImage != null && user!.profileImage!.isNotEmpty
//                             ? NetworkImage(user.profileImage!)
//                             : AssetImage(AppImages.profileimage) as ImageProvider,
//                         child: user?.profileImage == null || user!.profileImage!.isEmpty
//                             ? Icon(
//                                 Icons.person,
//                                 size: 30,
//                                 color: AppColors.primaryColor,
//                               )
//                             : null,
//                       ),

//                       2.w.width,

//                       // ── User Info ──
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 // ── Name ──
//                                 Flexible(
//                                   child: CustomTextWidget(
//                                     title: 'Hi $firstName',
//                                     fontWeight: FontWeight.w500,
//                                     fontSize: 16,
//                                   ),
//                                 ),
                                
//                                 // ── Premium Badge ──
//                                 if (user?.isPremium == true)
//                                   Padding(
//                                     padding: const EdgeInsets.only(left: 4),
//                                     child: SvgPicture.asset(
//                                       AppImages.diamond,
//                                       height: 3.h,
//                                     ),
//                                   ),
//                               ],
//                             ),

//                             // ── Welcome Message ──
//                             CustomTextWidget(
//                               title: 'Welcome Back Today',
//                               color: AppColors.black54,
//                               fontSize: 12,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),

//           // ... rest of your home screen content
//         ],
//       ),
//     );
//   }
// }