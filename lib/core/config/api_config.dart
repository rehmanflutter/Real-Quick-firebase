/// API keys and app config. Load from Firebase (appInfo) at startup.
class ApiConfig {
  static String? _openAiKey;
  static String? _elevenlabKey;
  static String? _stripePublishableKey;
  static String? _stripeSecretKey;
  static String? _email;
  static String? _appPassword;
  static String? _appName;

  static String? get openAiApiKey => _openAiKey;
  static String? get elevenlabApiKey => _elevenlabKey;
  static String? get stripePublishableKey => _stripePublishableKey;
  static String? get stripeSecretKey => _stripeSecretKey;
  static String? get email => _email;
  static String? get appPassword => _appPassword;
  static String? get appName => _appName;

  static String? _trimOrNull(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();

  static void setOpenAiKey(String? key) => _openAiKey = _trimOrNull(key);
  static void setElevenlabKey(String? key) => _elevenlabKey = _trimOrNull(key);
  static void setStripePublishableKey(String? key) => _stripePublishableKey = _trimOrNull(key);
  static void setStripeSecretKey(String? key) => _stripeSecretKey = _trimOrNull(key);
  static void setEmail(String? v) => _email = _trimOrNull(v);
  static void setAppPassword(String? v) => _appPassword = _trimOrNull(v);
  static void setAppName(String? v) => _appName = _trimOrNull(v);

  /// Apply all config from Firebase appInfo (call at app start after getAppInfo()).
  static void applyFromAppInfo({
    String? whisperApi,
    String? elevenlabApi,
    String? stripePublishableKey,
    String? stripeSecretKey,
    String? email,
    String? appPassword,
    String? appName,
  }) {
    if (whisperApi != null && whisperApi.trim().isNotEmpty) setOpenAiKey(whisperApi);
    if (elevenlabApi != null && elevenlabApi.trim().isNotEmpty) setElevenlabKey(elevenlabApi);
    if (stripePublishableKey != null && stripePublishableKey.trim().isNotEmpty) setStripePublishableKey(stripePublishableKey);
    if (stripeSecretKey != null && stripeSecretKey.trim().isNotEmpty) setStripeSecretKey(stripeSecretKey);
    if (email != null && email.trim().isNotEmpty) setEmail(email);
    if (appPassword != null && appPassword.trim().isNotEmpty) setAppPassword(appPassword);
    if (appName != null && appName.trim().isNotEmpty) setAppName(appName);
  }
}
