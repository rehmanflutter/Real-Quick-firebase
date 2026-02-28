import 'package:e_learning/View/Audio/aI_voiceover.dart';
import 'package:e_learning/View/Auth/forget_password.dart';
import 'package:e_learning/View/Auth/sign_in.dart';
import 'package:e_learning/View/Auth/sign_up.dart';
import 'package:e_learning/View/Drafts/draftsPage.dart';
import 'package:e_learning/View/Drafts/history_page.dart';
import 'package:e_learning/View/Premium/premium.dart';
import 'package:e_learning/View/SplashOnboarding/splash.dart';
import 'package:e_learning/View/VideoEditingExport/edit_style.dart';
import 'package:e_learning/View/VideoEditingExport/video_export.dart';
import 'package:e_learning/View/VideoEditingTrimDelete/%20edit_video.dart';
import 'package:e_learning/core/common/bottomAppBar/bottom_app_bar.dart';
import 'package:flutter/material.dart';

class AppRoutes {
  static const String splashScreen = '/SplashScreen';
  static const String signInPage = '/SignInPage';
  static const String signUpPage = '/SignUpPage';
  static const String forgetPassword = '/ForgetPassword';
  static const String premiumPage = '/PremiumPage';
  static const String bottomAppBarScreen = '/BottomAppBarScreen';
  static const String draftsPage = '/DraftsPage';
  static const String historyPage = '/HistoryPage';
  static const String editVideoPage = '/EditVideoPage';
  static const String videoExport = '/VideoExport';
  static const String editStyle = '/EditStyle';
  static const String aIVoiceover = '/AIVoiceover';
  // static const String profileScreen = '/ProfileScreen';
  // static const String createWorkoutChatPage = '/CreateWorkoutChatPage';
  // static const String signUpPage = '/SignUpPage';
  // static const String welcomePage = '/WelcomePage';
  // static const String onboarding = '/Onboarding';
  // static const String testScreenText = '/TestScreenText';
  // static const String testScreenText = '/TestScreenText';

  static Map<String, WidgetBuilder> get routes => {
    splashScreen: (_) => SplashScreen(),
    signInPage: (_) => SignInPage(), ////HomeWidgetExample(), //
    signUpPage: (_) => SignUpPage(),
    forgetPassword: (_) => ForgetPassword(),
    premiumPage: (_) => PremiumPage(),
    bottomAppBarScreen: (_) => BottomAppBarScreen(),
    draftsPage: (_) => DraftsPage(),
    // historyPage and editVideoPage are handled by onGenerateRoute in main.dart (no-animation) to avoid LateInitializationError
    videoExport: (_) => VideoExport(), 
    editStyle: (_) => EditStyle(),
    aIVoiceover: (_) => AIVoiceover(),
    // profileScreen: (_) => ProfileScreen(),
    // createWorkoutChatPage: (_) => CreateWorkoutChatPage(),
    // forgetPassword: (_) => ForgetPassword(), ////
    // welcomePage: (_) => WelcomePage(),
    // onboarding: (_) => Onboarding(),
  };
}
