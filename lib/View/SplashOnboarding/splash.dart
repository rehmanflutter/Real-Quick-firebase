import 'package:e_learning/Controller/AuthController/auth_controller.dart';
import 'package:e_learning/core/Service/firestore_service.dart';
import 'package:e_learning/View/SplashOnboarding/onboarding_screen.dart';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:e_learning/Routes/app_routes.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class SplashScreen extends StatefulWidget {
  SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    try {
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final authCtrl = Get.put(AuthController(), permanent: true);
        try {
          final firestoreUser = await FirestoreService().getUser(user.uid);
          if (firestoreUser != null) authCtrl.currentUser.value = firestoreUser;
        } catch (_) {}
        if (!mounted) return;
        Get.offAllNamed(AppRoutes.bottomAppBarScreen);
      } else {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => OnboardingScreen()),
        );
      }
    } catch (_) {
      if (!mounted) return;
      try {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => OnboardingScreen()),
        );
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _safeImage(AppImages.spTopContainer, 100.w),
            _safeImage(AppImages.splashPNG, 38.w),
            _safeImage(AppImages.spBottomContainer, 100.w),
          ],
        ),
      ),
    );
  }

  Widget _safeImage(String path, double width) {
    return Image.asset(
      path,
      width: width,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => SizedBox(width: width, height: 24),
    );
  }
}
