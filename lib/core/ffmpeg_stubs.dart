/// Lightweight no-op stubs for FFmpegKit types to allow the app to
/// compile and run without the native ffmpeg_kit_flutter_new plugin.
/// These DO NOT perform any real video processing – they only satisfy
/// the existing API calls so the rest of the app can function.

class FFmpegKit {
  static Future<_FakeSession> executeWithArguments(List<String> args) async {
    // No-op: pretend the command ran.
    return _FakeSession();
  }
}

class FFmpegKitConfig {
  static Future<void> setFontDirectoryList(List<String> dirs) async {
    // No-op in stub.
  }
}

class ReturnCode {
  static bool isSuccess(Object? code) {
    // In stub mode we never rely on the actual code value.
    // Let callers fall back to their "no output" branches.
    return false;
  }
}

class _FakeSession {
  Future<Object?> getReturnCode() async => null;
  Future<String> getOutput() async => '';
}

