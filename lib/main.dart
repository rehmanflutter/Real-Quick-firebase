import 'package:e_learning/Routes/app_routes.dart';
import 'package:e_learning/View/Drafts/history_page.dart';
import 'package:e_learning/View/VideoEditingTrimDelete/%20edit_video.dart';
import 'package:e_learning/core/common/no_animation_route.dart';
import 'package:e_learning/core/Service/firebase_options.dart';
import 'package:e_learning/core/common/app_keys.dart';
import 'package:e_learning/core/common/utils/Themes/app_themes.dart';
import 'package:e_learning/Model/app_info_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'dart:async';

void main() {
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      Stripe.merchantIdentifier = 'realquick';

      // Prevent app from closing on widget build errors (show screen instead).
      ErrorWidget.builder = (FlutterErrorDetails details) => Material(
        color: Colors.white,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                Text(
                  'Something went wrong.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey[800]),
                ),
              ],
            ),
          ),
        ),
      );

      bool firebaseOk = false;
      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        ).timeout(const Duration(seconds: 12));
        firebaseOk = Firebase.apps.isNotEmpty;
      } catch (_) {}

      if (firebaseOk) {
        FlutterError.onError = (details) {
          try {
            FirebaseCrashlytics.instance.recordFlutterFatalError(details);
          } catch (_) {}
        };
        // Load appInfo from Firestore into AppInfo model (single source of truth)
        await AppInfoModel.loadFromFirestore();
      }

      runApp(MyApp(firebaseReady: firebaseOk));
    },
    (error, stack) {
      try {
        if (Firebase.apps.isNotEmpty) {
          FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        }
      } catch (_) {}
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.firebaseReady = true});
  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    if (!firebaseReady) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Unable to connect. Check internet and try again.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return ResponsiveSizer(
      builder: (context, orientation, screenType) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Real Quick',
          theme: AppThemes.lightTheme,
          scaffoldMessengerKey: scaffoldMessengerKey,
          routes: AppRoutes.routes,
          initialRoute: AppRoutes.splashScreen,
          onGenerateRoute: (settings) {
            if (settings.name == AppRoutes.historyPage) {
              return NoAnimationPageRoute(
                settings: settings,
                builder: (_) => const HistoryPage(),
              );
            }
            if (settings.name == AppRoutes.editVideoPage) {
              return NoAnimationPageRoute(
                settings: settings,
                builder: (_) => EditVideoPage(),
              );
            }
            return null;
          },
        );
      },
    );
  }
}
