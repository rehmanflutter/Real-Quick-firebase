import 'package:e_learning/Controller/HomeController/edit_video_page_controller.dart';
import 'package:e_learning/Routes/app_routes.dart';
import 'package:e_learning/core/Extension/extension.dart';
import 'package:e_learning/core/common/app_text.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/core/common/widgets/custamContainer.dart';
import 'package:e_learning/core/common/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/instance_manager.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class EditVideoPage extends StatelessWidget {
  EditVideoPage({super.key});
  final controller = Get.put(EditVideoPageController());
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
                SvgPicture.asset(AppImages.backButtonwhite),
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
          CustomContainer(
            height: 54.h,
            width: double.infinity,
            imageDecoration: DecorationImage(
              image: AssetImage(AppImages.imagedame),
              fit: BoxFit.cover,
            ),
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
                  width: 90.w,
                  child: Column(
                    children: [
                      CustomContainer(
                        // color: Colors.amber,
                        width: 90.w,
                        height: 4.h,

                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (context, index) {
                            return CustomContainer(
                              color: Colors.amber,
                              width: 10.w,
                              height: 4.h,
                              imageDecoration: DecorationImage(
                                image: AssetImage(AppImages.add_caption),
                                fit: BoxFit.fill,
                              ),
                            );
                          },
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
                  return Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: CustomContainer(
                      // width: 30.w,
                      height: 5.h,
                      imageDecoration: DecorationImage(
                        image: AssetImage(AppImages.glassefect),
                        fit: BoxFit.fill,
                      ),
                      // color: Colors.amber,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SvgPicture.asset(
                              controller.editFeature[index].image,
                            ),
                            2.w.width,
                            CustomTextWidget(
                              title: controller.editFeature[index].title,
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
}
