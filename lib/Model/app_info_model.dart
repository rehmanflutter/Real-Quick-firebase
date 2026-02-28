import 'package:e_learning/core/Service/firestore_service.dart';
import 'package:e_learning/core/config/api_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

/// Single source of truth for app config (Firebase appInfo).
/// Load once at startup via [AppInfoModel.loadFromFirestore], then read from [AppInfoModel.current].
class AppInfoModel {
  final String? email;
  final String? appPassword;
  final String? appName;
  final String? elevenlabApi;
  final String? wishperApi;
  final String? stripePublishableKey;
  final String? stripeSecretKey;

  AppInfoModel({
    this.email,
    this.appPassword,
    this.appName,
    this.elevenlabApi,
    this.wishperApi,
    this.stripePublishableKey,
    this.stripeSecretKey,
  });

  /// Build from Firestore appInfo config (same keys/parsing as [AppInfoConfig]).
  factory AppInfoModel.fromConfig(AppInfoConfig config) {
    return AppInfoModel(
      email: _trimOrNull(config.email),
      appPassword: _trimOrNull(config.appPassword),
      appName: _trimOrNull(config.appName),
      elevenlabApi: _trimOrNull(config.elevenlabApi),
      wishperApi: _trimOrNull(config.wishperApi),
      stripePublishableKey: _trimOrNull(config.stripePublishableKey),
      stripeSecretKey: _trimOrNull(config.stripeSecretKey),
    );
  }

  static String? _trimOrNull(String? v) =>
      (v == null || v.trim().isEmpty) ? null : v.trim();

  /// Loaded instance — set after [loadFromFirestore]. Get config from here everywhere.
  static AppInfoModel? _current;
  static AppInfoModel? get current => _current;

  /// Fetch appInfo from Firestore, save into [current], sync to [ApiConfig], set Stripe key.
  /// Call once at app start (e.g. in main after Firebase init).
  static Future<void> loadFromFirestore() async {
    try {
      final config = await FirestoreService().getAppInfo();
      _current = AppInfoModel.fromConfig(config);

      ApiConfig.applyFromAppInfo(
        whisperApi: _current!.wishperApi,
        elevenlabApi: _current!.elevenlabApi,
        stripePublishableKey: _current!.stripePublishableKey,
        stripeSecretKey: _current!.stripeSecretKey,
        email: _current!.email,
        appPassword: _current!.appPassword,
        appName: _current!.appName,
      );

      if (_current!.stripePublishableKey != null) {
        Stripe.publishableKey = _current!.stripePublishableKey!;
      }

      if (kDebugMode) {
        debugPrint(
            '✅ AppInfo saved: stripePk=${_current!.stripePublishableKey != null ? "ok" : "null"} '
            'stripeSk=${_current!.stripeSecretKey != null ? "ok" : "null"} '
            'email=${_current!.email != null ? "ok" : "null"}');
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ AppInfo.loadFromFirestore: $e');
        debugPrint(st.toString());
      }
    }
  }
}
