# Flutter plugin: suppress R8 missing class (plugin referenced but not on classpath)
-dontwarn com.josephcrowell.flutter_sound_record.FlutterSoundRecordPlugin

# Keep Flutter embedding and all plugins (release APK = debug behaviour, no channel-error)
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugins.** { *; }
-if class * implements io.flutter.embedding.engine.plugins.FlutterPlugin
-keep class <1> { *; }

# Video player (Pigeon: AndroidVideoPlayerApi.createForTextureView)
-keep class io.flutter.plugins.videoplayer.** { *; }
-keep class io.flutter.plugins.video_player_android.** { *; }
-keep class com.pauldemarco.flutter_plugins.videoplayer.** { *; }
-keep class **.AndroidVideoPlayerApi** { *; }
-keep class **.VideoPlayerPlugin** { *; }
-dontwarn io.flutter.plugins.video_player_android.**

# FFmpegKit (JNI / release crash)
-keep class com.antonkarpenko.ffmpegkit.** { *; }

# Image picker (Pigeon channel: ImagePickerApi.pickMedia / pickVideos)
-keep class io.flutter.plugins.imagepicker.** { *; }
-keep class dev.flutter.pigeon.image_picker_android.** { *; }

# File picker (fallback when image_picker channel fails in release)
-keep class com.mr.flutter.plugin.filepicker.** { *; }
-keep class io.flutter.plugins.filepicker.** { *; }
