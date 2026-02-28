// import 'package:e_learning/Routes/app_routes.dart';
// import 'package:e_learning/core/Extension/extension.dart';
// import 'package:e_learning/core/common/app_text.dart';
// import 'package:e_learning/core/common/utils/Themes/app_color.dart';
// import 'package:e_learning/core/common/utils/app_images.dart';
// import 'package:e_learning/core/common/utils/text_field_custam.dart';
// import 'package:e_learning/core/common/widgets/custamContainer.dart';
// import 'package:e_learning/core/common/widgets/custom_Button.dart';
// import 'package:e_learning/core/common/widgets/glass_container.dart';
// import 'package:flutter/material.dart';
// import 'package:responsive_sizer/responsive_sizer.dart';

// class SignUpPage extends StatelessWidget {
//   const SignUpPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: CustomContainer(
//         height: double.infinity,
//         width: double.infinity,
//         imageDecoration: DecorationImage(
//           image: AssetImage(AppImages.background),
//           fit: BoxFit.cover,
//         ),
//         child: GlassContainer(
//           child: SizedBox(
//             height: 80.h,
//             width: 90.w,

//             child: Padding(
//               padding: EdgeInsets.symmetric(horizontal: 3.w),
//               child: Column(
//                 children: [
//                   3.h.height,
//                   CustomTextWidget(
//                     title: 'Sign up',
//                     fontSize: 18,
//                     fontWeight: FontWeight.w600,
//                   ),
//                   2.h.height,
//                   CustomTextField(hintText: 'Enter your email', title: 'Email'),
//                   2.h.height,
//                   CustomTextField(
//                     hintText: 'Enter your password',
//                     title: 'Password',
//                   ),
//                   2.h.height,
//                   CustomTextField(
//                     hintText: 'Re-enter password',
//                     title: 'Confirm Password',
//                   ),
//                   Expanded(child: SizedBox()),
//                   MainCustomButton(
//                     title: 'Continue',
//                     onTap: () {
//                       Navigator.pushNamed(context, AppRoutes.premiumPage);
//                     },
//                   ),
//                   2.h.height,
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       CustomTextWidget(
//                         title: 'Already have an account?',
//                         color: Colors.black54,
//                       ),
//                       GestureDetector(
//                         onTap: () {
//                           Navigator.pop(context);
//                         },
//                         child: CustomTextWidget(
//                           title: ' Sign in',
//                           color: AppColors.primaryColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                   2.h.height,
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }\

import 'package:e_learning/Controller/AuthController/auth_controller.dart';
import 'package:e_learning/Routes/app_routes.dart';
import 'package:e_learning/core/Extension/extension.dart';
import 'package:e_learning/core/common/app_text.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/core/common/utils/text_field_custam.dart';
import 'package:e_learning/core/common/widgets/custamContainer.dart';
import 'package:e_learning/core/common/widgets/custom_Button.dart';
import 'package:e_learning/core/common/widgets/glass_container.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController controller = Get.put(AuthController());

    return Scaffold(
      body: CustomContainer(
        height: double.infinity,
        width: double.infinity,
        imageDecoration: DecorationImage(
          image: AssetImage(AppImages.background),
          fit: BoxFit.cover,
        ),
        child: GlassContainer(
          child: SizedBox(
            height: 85.h,
            width: 90.w,
            child: Form(
              key: controller.signUpFormKey,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      3.h.height,

                      // ── Title ──
                      CustomTextWidget(
                        title: 'Sign Up',
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),

                      2.h.height,

                      // ── Full Name ──
                      CustomTextField(
                        hintText: 'Enter your full name',
                        title: 'Full Name',
                        controller: controller.nameController,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),

                      2.h.height,

                      // ── Email ──
                      CustomTextField(
                        hintText: 'Enter your email',
                        title: 'Email',
                        controller: controller.emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your email';
                          }
                          if (!GetUtils.isEmail(value)) {
                            return 'Please enter a valid email';
                          }
                          return null;
                        },
                      ),

                      // 2.h.height,

                      // // ── Phone Number ──
                      // CustomTextField(
                      //   hintText: 'Enter your phone number',
                      //   title: 'Phone Number',
                      //   controller: controller.phoneController,
                      //   keyboardType: TextInputType.phone,
                      //   validator: (value) {
                      //     if (value == null || value.isEmpty) {
                      //       return 'Please enter your phone number';
                      //     }
                      //     return null;
                      //   },
                      // ),
                      2.h.height,

                      // ── Password ──        ✅ obscur  ✅ lastIcon
                      Obx(
                        () => CustomTextField(
                          hintText: 'Enter your password',
                          title: 'Password',
                          controller: controller.passwordController,
                          obscur:
                              !controller.isPasswordVisible.value, // ✅ FIXED
                          lastIcon: GestureDetector(
                            // ✅ FIXED
                            onTap: controller.togglePassword,
                            child: Icon(
                              controller.isPasswordVisible.value
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.grey,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters';
                            }
                            return null;
                          },
                        ),
                      ),

                      2.h.height,

                      // ── Confirm Password ──  ✅ obscur  ✅ lastIcon
                      Obx(
                        () => CustomTextField(
                          hintText: 'Confirm your password',
                          title: 'Confirm Password',
                          controller: controller.confirmPasswordController,
                          obscur: !controller
                              .isConfirmPasswordVisible
                              .value, // ✅ FIXED
                          lastIcon: GestureDetector(
                            // ✅ FIXED
                            onTap: controller.toggleConfirmPassword,
                            child: Icon(
                              controller.isConfirmPasswordVisible.value
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.grey,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please confirm your password';
                            }
                            if (value != controller.passwordController.text) {
                              return 'Passwords do not match';
                            }
                            return null;
                          },
                        ),
                      ),

                      // Expanded(child: SizedBox()),
                      15.h.height,
                      // ── Create Account Button ──
                      Obx(
                        () => MainCustomButton(
                          title: 'Create Account',

                          loading: controller.isLoading.value ? true : false,
                          onTap: controller.signUp,
                        ),
                      ),

                      2.h.height,

                      // ── Already have account ──
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomTextWidget(
                            title: 'Already have an account? ',
                            color: Colors.black54,
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: CustomTextWidget(
                              title: ' Sign In',
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ],
                      ),

                      2.h.height,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
