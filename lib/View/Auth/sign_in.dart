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

// class SignInPage extends StatelessWidget {
//   const SignInPage({super.key});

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
//                     title: 'Sign in',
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
//                   1.h.height,
//                   Align(
//                     alignment: Alignment.centerRight,
//                     child: GestureDetector(
//                       onTap: () {
//                         Navigator.pushNamed(context, AppRoutes.forgetPassword);
//                       },
//                       child: CustomTextWidget(
//                         title: 'Forget password',
//                         color: AppColors.primaryColor,
//                       ),
//                     ),
//                   ),
//                   Expanded(child: SizedBox()),
//                   MainCustomButton(
//                     title: 'Continue',
//                     onTap: () {
//                       Navigator.pushNamed(
//                         context,
//                         AppRoutes.bottomAppBarScreen,
//                       );
//                     },
//                   ),
//                   2.h.height,
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       CustomTextWidget(
//                         title: 'Don’t have an account? ',
//                         color: Colors.black54,
//                       ),
//                       GestureDetector(
//                         onTap: () {
//                           Navigator.pushNamed(context, AppRoutes.signUpPage);
//                         },
//                         child: CustomTextWidget(
//                           title: ' Sign Up',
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
// }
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

class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ── Init Controller ──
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
            height: 80.h,
            width: 90.w,
            child: Form(
              key: controller.signInFormKey, // ✅ Add Form Key
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                child: Column(
                  children: [
                    3.h.height,

                    // ── Title ──
                    CustomTextWidget(
                      title: 'Sign in',
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),

                    2.h.height,

                    // ── Email Field ──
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

                    2.h.height,

                    // ── Password Field ──
                    Obx(
                      () => CustomTextField(
                        hintText: 'Enter your password',
                        title: 'Password',
                        controller: controller.passwordController,
                        obscur: !controller.isPasswordVisible.value,
                        lastIcon: GestureDetector(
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

                    1.h.height,

                    // ── Forget Password ──
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            AppRoutes.forgetPassword,
                          );
                        },
                        child: CustomTextWidget(
                          title: 'Forget password',
                          color: AppColors.primaryColor,
                        ),
                      ),
                    ),

                    Expanded(child: SizedBox()),

                    // ── Continue Button ──
                    Obx(
                      () => MainCustomButton(
                        title: controller.isLoading.value
                            ? 'Signing in...'
                            : 'Continue',
                        onTap: controller.login,
                      ),
                    ),

                    2.h.height,

                    // ── Sign Up Link ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CustomTextWidget(
                          title: 'Don\'t have an account? ',
                          color: Colors.black54,
                        ),
                        GestureDetector(
                          onTap: () {
                            // ✅ Clear fields before going to signup
                            controller.clearFields();
                            Navigator.pushNamed(context, AppRoutes.signUpPage);
                          },
                          child: CustomTextWidget(
                            title: ' Sign Up',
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
    );
  }
}
