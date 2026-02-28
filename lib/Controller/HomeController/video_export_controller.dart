import 'dart:io';
import 'package:flutter/material.dart';
import 'package:e_learning/Controller/AuthController/auth_controller.dart';
import 'package:e_learning/Controller/HomeController/history_controller.dart';
import 'package:e_learning/core/Config/subscription_config.dart';
import 'package:e_learning/core/Service/email_delivery_service.dart';
import 'package:e_learning/core/Service/firestore_service.dart';
import 'package:e_learning/core/Service/scorm_service.dart';
import 'package:e_learning/core/Service/storage_service.dart';
import 'package:e_learning/Model/caption_model.dart';
import 'package:e_learning/Model/export_data_model.dart';
import 'package:e_learning/Model/publish_history_model.dart';
import 'dart:io' show Platform;
import 'package:e_learning/core/ffmpeg_stubs.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';

class VideoExportController extends GetxController {
  TextEditingController emailController = TextEditingController();

  /// User's registered email (index 0) + up to 5 additional addresses = max 6 recipients for delivery.
  final RxList<String> emailList = <String>[].obs;
  RxInt selectedStandard = 0.obs;

  /// Indices of selected emails (checkboxes). At least one required; max 6.
  RxList<int> selectedEmails = <int>[].obs;

  static const int maxDeliveryEmails = 6;
  static const int maxAdditionalEmails = 5;

  ExportDataModel? exportData;
  final isExporting = false.obs;
  final exportProgress = 0.0.obs;
  final exportedPath = ''.obs;
  final exportSavePath = ''.obs;

  static const scormTypes = ['SCORM 1.2', 'SCORM 2004', 'AICC', 'xAPI', 'CMI5'];

  @override
  void onInit() {
    super.onInit();
    _loadExportData();
    _loadExportSavePath();
    _loadUserEmails();
  }

  void _loadUserEmails() {
    if (Get.isRegistered<AuthController>()) {
      final user = Get.find<AuthController>().currentUser.value;
      final userEmail = user?.email;
      if (userEmail != null && userEmail.isNotEmpty) {
        if (emailList.isEmpty || emailList[0] != userEmail) {
          emailList.insert(0, userEmail);
          if (emailList.length > maxDeliveryEmails) {
            emailList.removeRange(maxDeliveryEmails, emailList.length);
          }
          if (selectedEmails.isEmpty || !selectedEmails.contains(0)) {
            selectedEmails.add(0);
          }
        }
      }
    }
    if (emailList.isEmpty) {
      emailList.add('user@example.com');
      selectedEmails.add(0);
    }
  }

  Future<void> _loadExportSavePath() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      exportSavePath.value = '${dir.path}/ElearningExports';
    } catch (_) {
      exportSavePath.value = 'Documents/ElearningExports';
    }
  }

  void _loadExportData() {
    final args = Get.arguments;
    if (args is ExportDataModel) {
      exportData = args;
    }
  }

  void toggleEmail(int index) {
    if (index < 0 || index >= emailList.length) return;
    if (selectedEmails.contains(index)) {
      if (selectedEmails.length <= 1) return;
      selectedEmails.remove(index);
    } else {
      if (selectedEmails.length >= maxDeliveryEmails) return;
      selectedEmails.add(index);
    }
  }

  bool get canAddMoreEmails => emailList.length < maxDeliveryEmails;

  void addEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isEmpty) return;
    if (emailList.length >= maxDeliveryEmails) return;
    if (emailList.contains(trimmed)) return;
    emailList.add(trimmed);
  }

  void removeEmailAt(int index) {
    if (index <= 0 || index >= emailList.length) return;
    emailList.removeAt(index);
    selectedEmails.remove(index);
    final updated = selectedEmails
        .map((i) => i > index ? i - 1 : i)
        .where((i) => i >= 0)
        .toList();
    selectedEmails.assignAll(updated);
  }

  void select(int index) {
    selectedStandard.value = index;
  }

  int get videoCount => exportData?.videoPaths.length ?? 0;
  int get audioCount => exportData?.audioPaths.length ?? 0;
  int get captionCount => exportData?.captionItems.length ?? 0;

  bool get canExport =>
      videoCount > 0 &&
      (exportData?.videoPaths.every((p) => File(p).existsSync()) ?? false);

  String get exportFileName {
    if (exportData == null || exportData!.videoPaths.isEmpty) return 'No video';
    final base = exportData!.videoPaths.length > 1 ? 'Combined' : 'Export';
    return '$base.mp4';
  }

  /// CapCut-style title for new video save: "Video_27-Jan-2025_14-30"
  String get historySaveTitle {
    final now = DateTime.now();
    final date =
        '${now.day.toString().padLeft(2, '0')}-${_month(now.month)}-${now.year}';
    final time =
        '${now.hour.toString().padLeft(2, '0')}-${now.minute.toString().padLeft(2, '0')}';
    return 'Video_${date}_$time';
  }

  static String _month(int m) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[(m - 1).clamp(0, 11)];
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }

  /// Build ASS subtitle content for FFmpeg subtitles filter (works on mobile without fontconfig).
  String _buildAssContent(List<CaptionModel> captions) {
    final buffer = StringBuffer();
    buffer.writeln('[Script Info]');
    buffer.writeln('ScriptType: v4.00+');
    buffer.writeln('WrapStyle: 0'); // 0 = smart wrap so text stays in frame
    buffer.writeln('[V4+ Styles]');
    buffer.writeln(
        'Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding');
    for (var i = 0; i < captions.length; i++) {
      final c = captions[i];
      final color = c.color;
      final a = (color.alpha / 255).clamp(0.0, 1.0);
      final r = color.red;
      final g = color.green;
      final b = color.blue;
      final assColor = '&H${(a * 255).round().toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${r.toRadixString(16).padLeft(2, '0')}';
      final pos = (c.position).toLowerCase();
      final align = pos == 'top' ? '8' : (pos == 'center' ? '5' : '2');
      final fontSize = (c.fontSize * 1.5).round().clamp(12, 72);
      // Use DejaVu Sans (bundled with FFmpeg/libass on many platforms) so captions render on mobile
      // MarginL, MarginR 40 so text wraps within frame and does not overflow
      buffer.writeln(
          'Style: Style$i,DejaVu Sans,$fontSize,$assColor,&H000000FF,&H00000000,&H80000000,0,0,0,0,100,100,0,0,1,2,0,$align,40,40,10,1');
    }
    buffer.writeln('[Events]');
    buffer.writeln(
        'Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text');
    for (var i = 0; i < captions.length; i++) {
      final c = captions[i];
      final start = c.startSeconds ?? 0.0;
      final end = c.endSeconds ?? (start + 2.0);
      final startStr = _assTime(start);
      final endStr = _assTime(end);
      final lines = _wrapText(c.text);
      if (lines.isEmpty) continue;
      // ASS newline is \N so overflow text shows on new line
      final text = lines.join(r'\N');
      buffer.writeln('Dialogue: 0,$startStr,$endStr,Style$i,,0,0,0,,$text');
    }
    return buffer.toString();
  }

  static String _assTime(double seconds) {
    final h = (seconds ~/ 3600).toString().padLeft(1, '0');
    final m = ((seconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).floor();
    final cs = ((seconds % 1) * 100).round().clamp(0, 99);
    return '$h:${m}:${s.toString().padLeft(2, '0')}.${cs.toString().padLeft(2, '0')}';
  }

  /// Wrap text into lines (word wrap) so overflow shows on new line. Max chars per line.
  static const int _maxCharsPerLine = 38;

  static List<String> _wrapText(String text, [int maxChars = _maxCharsPerLine]) {
    final trimmed = text.replaceAll('\n', ' ').trim();
    if (trimmed.isEmpty) return [];
    if (trimmed.length <= maxChars) return [trimmed];
    final lines = <String>[];
    var start = 0;
    while (start < trimmed.length) {
      var end = (start + maxChars).clamp(0, trimmed.length);
      if (end < trimmed.length) {
        final lastSpace = trimmed.lastIndexOf(' ', end);
        if (lastSpace > start) end = lastSpace + 1;
      }
      lines.add(trimmed.substring(start, end).trim());
      start = end;
    }
    return lines;
  }

  /// Escape caption text for FFmpeg drawtext filter (single quotes and backslashes).
  static String _escapeDrawtext(String text) {
    return text.replaceAll(r'\', r'\\').replaceAll("'", r"'\''");
  }

  /// Build drawtext filter chain to burn captions (multi-line: overflow on new line).
  String _buildDrawtextFilter(List<CaptionModel> captions) {
    final parts = <String>[];
    const lineSpacing = 8;
    for (final c in captions) {
      final start = c.startSeconds ?? 0.0;
      final end = c.endSeconds ?? (start + 2.0);
      final lines = _wrapText(c.text);
      if (lines.isEmpty) continue;
      final fontSize = (c.fontSize * 1.5).round().clamp(12, 72);
      final lineHeight = fontSize + lineSpacing;
      final pos = (c.position).toLowerCase();
      final r = c.color.red;
      final g = c.color.green;
      final b = c.color.blue;
      final fontcolor = '0x${r.toRadixString(16).padLeft(2, '0')}${g.toRadixString(16).padLeft(2, '0')}${b.toRadixString(16).padLeft(2, '0')}';
      final nLines = lines.length;
      for (var i = 0; i < lines.length; i++) {
        final escaped = _escapeDrawtext(lines[i]);
        final yExpr = pos == 'top'
            ? '50+$i*$lineHeight'
            : pos == 'center'
                ? '(h-${nLines * lineHeight})/2+$i*$lineHeight'
                : 'h-80-${(nLines - 1 - i) * lineHeight}';
        parts.add(
          "drawtext=enable='between(t,$start,$end)':text='$escaped':x=(w-text_w)/2:y=$yExpr:fontsize=$fontSize:fontcolor=$fontcolor",
        );
      }
    }
    return parts.join(',');
  }

  /// Build one validated caption list: non-empty text, start/end filled if null, sorted by start.
  /// Use this same list for burn-in and for SCORM ZIP so captions match.
  List<CaptionModel> _validatedCaptions(List<CaptionModel> captionItems) {
    if (captionItems.isEmpty) return [];
    final withText = captionItems
        .where((c) => c.text.trim().isNotEmpty)
        .map<CaptionModel>((c) {
          final start = c.startSeconds ?? 0.0;
          final end = c.endSeconds ?? (start + 2.0);
          return c.copyWith(
            startSeconds: start,
            endSeconds: end <= start ? start + 2.0 : end,
          );
        })
        .toList();
    withText.sort(
      (a, b) => (a.startSeconds ?? 0).compareTo(b.startSeconds ?? 0),
    );
    return withText;
  }

  Future<String?> exportVideo() async {
    if (exportData == null) _loadExportData();
    if (exportData == null || exportData!.videoPaths.isEmpty) {
      debugPrint('[Error] No video to export');
      return null;
    }

    // 1) Validate: all video paths exist
    final missingVideos = exportData!.videoPaths
        .where((p) => !File(p).existsSync())
        .toList();
    if (missingVideos.isNotEmpty) {
      debugPrint('[Error] Video file(s) not found');
      return null;
    }

    // 2) Validate: all audio paths exist (if any)
    final missingAudios = exportData!.audioPaths
        .where((p) => !File(p).existsSync())
        .toList();
    if (missingAudios.isNotEmpty) {
      // Get.snackbar(
      //   'Error',
      //   'Audio file(s) not found',
      //   snackPosition: SnackPosition.BOTTOM,
      // );
      return null;
    }

    // 3) One validated caption list: compare/align captions, use for both burn-in and ZIP
    final validatedCaptions = _validatedCaptions(exportData!.captionItems);
    if (exportData!.captionItems.isNotEmpty && validatedCaptions.isEmpty) {
      debugPrint('Export: captionItems had ${exportData!.captionItems.length} items but none had non-empty text');
    }

    isExporting.value = true;
    exportProgress.value = 0;
    exportedPath.value = '';

    try {
      final dir = await getApplicationDocumentsDirectory();
      final exportDir = Directory('${dir.path}/ElearningExports');
      if (!await exportDir.exists()) await exportDir.create(recursive: true);

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      String currentPath = exportData!.videoPaths.first;

      // 1. Concat multiple videos
      if (exportData!.videoPaths.length > 1) {
        final listFile = File('${dir.path}/concat_list_$timestamp.txt');
        final sb = StringBuffer();
        for (final p in exportData!.videoPaths) {
          final path = File(p).absolute.path.replaceAll("'", "'\\''");
          sb.writeln("file '$path'");
        }
        await listFile.writeAsString(sb.toString());

        currentPath = '${dir.path}/concat_$timestamp.mp4';
        final concatArgs = [
          '-f',
          'concat',
          '-safe',
          '0',
          '-i',
          listFile.path,
          '-c',
          'copy',
          currentPath,
        ];
        final concatSession = await FFmpegKit.executeWithArguments(concatArgs);
        final concatCode = await concatSession.getReturnCode();
        await listFile.delete();
        if (!ReturnCode.isSuccess(concatCode)) {
          debugPrint('[Error] Failed to merge videos');
          isExporting.value = false;
          return null;
        }
        exportProgress.value = 0.35;
      } else {
        exportProgress.value = 0.2;
      }

      // 2. Add overlay audio (replace video audio with overlay - combines audio)
      final validAudios = exportData!.audioPaths
          .where((p) => File(p).existsSync())
          .toList();
      if (validAudios.isNotEmpty) {
        final withAudioPath = '${dir.path}/with_audio_$timestamp.mp4';
        List<String> audioArgs = ['-i', currentPath];
        for (final ap in validAudios) {
          audioArgs.addAll(['-i', ap]);
        }
        if (validAudios.length == 1) {
          audioArgs.addAll([
            '-map',
            '0:v',
            '-map',
            '1:a',
            '-c:v',
            'copy',
            '-shortest',
            withAudioPath,
          ]);
        } else {
          final amixInputs = List.generate(
            validAudios.length,
            (i) => '[${i + 1}:a]',
          ).join('');
          audioArgs.addAll([
            '-filter_complex',
            '$amixInputs amix=inputs=${validAudios.length}:duration=longest[aout]',
            '-map',
            '0:v',
            '-map',
            '[aout]',
            '-c:v',
            'copy',
            '-shortest',
            withAudioPath,
          ]);
        }
        final session = await FFmpegKit.executeWithArguments(audioArgs);
        final code = await session.getReturnCode();
        if (ReturnCode.isSuccess(code)) {
          if (currentPath.startsWith(dir.path)) {
            try {
              await File(currentPath).delete();
            } catch (_) {}
          }
          currentPath = withAudioPath;
        }
        exportProgress.value = 0.6;
      }

      // 4. Burn captions into video (drawtext first - works everywhere; ASS as fallback)
      final outputPath = '${exportDir.path}/export_$timestamp.mp4';
      bool captionBurnDone = false;
      if (validatedCaptions.isNotEmpty) {
        // Ensure FFmpeg can find fonts (needed for drawtext/subtitles on Android/iOS)
        try {
          if (Platform.isAndroid) {
            FFmpegKitConfig.setFontDirectoryList(['/system/fonts']);
          } else if (Platform.isIOS) {
            FFmpegKitConfig.setFontDirectoryList(['/System/Library/Fonts']);
          }
        } catch (_) {}
        // Try drawtext first (no external files, uses system fonts)
        final drawtextFilter = _buildDrawtextFilter(validatedCaptions);
        if (drawtextFilter.isNotEmpty) {
          final drawtextArgs = [
            '-i',
            currentPath,
            '-vf',
            drawtextFilter,
            '-c:v',
            'libx264',
            '-preset',
            'fast',
            '-crf',
            '23',
            '-c:a',
            'copy',
            '-movflags',
            '+faststart',
            outputPath,
          ];
          final drawtextSession = await FFmpegKit.executeWithArguments(drawtextArgs);
          final drawtextCode = await drawtextSession.getReturnCode();
          if (ReturnCode.isSuccess(drawtextCode)) {
            captionBurnDone = true;
          } else {
            final drawtextOut = await drawtextSession.getOutput();
            debugPrint('Drawtext caption burn-in failed. Output: $drawtextOut');
          }
        }
        // Fallback to ASS subtitles if drawtext failed
        if (!captionBurnDone) {
          final assPath = '${dir.path}/captions_$timestamp.ass';
          final assContent = _buildAssContent(validatedCaptions);
          try {
            await File(assPath).writeAsString(assContent, flush: true);
          } catch (e) {
            debugPrint('ASS write error: $e');
          }
          if (await File(assPath).exists()) {
            final pathNormalized = assPath.replaceAll(r'\', '/');
            final hasSpecialChars = pathNormalized.contains(' ') || pathNormalized.contains("'") || pathNormalized.contains(':');
            final pathForFilter = hasSpecialChars ? pathNormalized.replaceAll("'", r"'\''") : pathNormalized;
            final subtitlesFilter = hasSpecialChars ? "subtitles='$pathForFilter'" : 'subtitles=$pathForFilter';
            final captionArgs = [
              '-i',
              currentPath,
              '-vf',
              subtitlesFilter,
              '-c:v',
              'libx264',
              '-preset',
              'fast',
              '-crf',
              '23',
              '-c:a',
              'copy',
              '-movflags',
              '+faststart',
              outputPath,
            ];
            final session = await FFmpegKit.executeWithArguments(captionArgs);
            final code = await session.getReturnCode();
            try {
              await File(assPath).delete();
            } catch (_) {}
            if (ReturnCode.isSuccess(code)) {
              captionBurnDone = true;
            } else {
              final output = await session.getOutput();
              debugPrint('ASS caption burn-in failed. Output: $output');
            }
          }
        }
        if (!captionBurnDone) {
          try {
            await File(currentPath).copy(outputPath);
          } catch (_) {}
          debugPrint('[Caption warning] Captions could not be applied');
        }
      }
      if (!File(outputPath).existsSync()) {
        try {
          await File(currentPath).copy(outputPath);
        } catch (_) {
          debugPrint('[Error] Failed to save output file');
          isExporting.value = false;
          return null;
        }
        if (currentPath.startsWith(dir.path)) {
          try {
            await File(currentPath).delete();
          } catch (_) {}
        }
      }

      exportProgress.value = 1.0;
      exportedPath.value = outputPath;
      debugPrint('[Success] Video exported to ${exportDir.path}');

      // Save to history (local + Firebase if signed in)
      try {
        final historyCtrl = Get.isRegistered<HistoryController>()
            ? Get.find<HistoryController>()
            : Get.put(HistoryController(), permanent: true);
        await historyCtrl.saveExportedVideoToHistory(
          localFilePath: outputPath,
          title: historySaveTitle,
          durationSeconds: 0,
          videoClipsCount: videoCount,
          audioTracksCount: audioCount,
          captionsCount: captionCount,
        );
      } catch (e) {
        debugPrint('History save error: $e');
      }

      // SCORM ZIP + publish history (Free: 5/month, Paid: 50/month) + optional extra credits (IAP)
      try {
        final uid = FirebaseAuth.instance.currentUser?.uid;
        if (uid != null) {
          final firestore = FirestoreService();
          final isPremium = Get.isRegistered<AuthController>()
              ? (Get.find<AuthController>().currentUser.value?.isPremium ??
                    false)
              : false;
          final limit = SubscriptionConfig.publishLimit(isPremium);
          final used = await firestore.getPublishCountThisMonth(uid);
          final extraCredits = await firestore.getExtraPublishCredits(uid);
          final canPublish = used < limit || extraCredits > 0;
          if (canPublish) {
            final scormType =
                scormTypes[selectedStandard.value.clamp(
                  0,
                  scormTypes.length - 1,
                )];
            final zipPath = await ScormService.buildScormZip(
              outputVideoPath: outputPath,
              scormType: scormType,
              title: historySaveTitle,
              captions: validatedCaptions,
            );
            if (zipPath != null) {
              final zipFile = File(zipPath);
              final url = await StorageService().uploadScormZip(zipFile, uid);
              if (url != null) {
                final item = PublishHistoryModel(
                  id: '${uid}_${DateTime.now().millisecondsSinceEpoch}',
                  userId: uid,
                  title: historySaveTitle,
                  downloadUrl: url,
                  scormType: scormType,
                  recipientEmails: selectedEmails
                      .where((i) => i >= 0 && i < emailList.length)
                      .map((i) => emailList[i])
                      .where((e) => e.isNotEmpty)
                      .toList(),
                  createdAt: DateTime.now(),
                );
                await firestore.savePublishHistory(item);
                if (used < limit) {
                  await firestore.incrementPublishCount(uid, isPremium);
                } else {
                  await firestore.consumePublishCredit(uid);
                }
                if (item.recipientEmails.isNotEmpty) {
                  final emailError = await EmailDeliveryService.sendScormLink(
                    downloadUrl: url,
                    recipientEmails: item.recipientEmails,
                    title: historySaveTitle,
                  );
                  if (emailError != null) {
                    debugPrint('[Email not sent] $emailError');
                  } else {
                    debugPrint('[Email sent] Download link sent to ${item.recipientEmails.length} recipient(s). Check inbox (and spam).');
                  }
                } else {
                  debugPrint('[No email selected] Select at least one email on the export screen to receive the download link.');
                }
              }
            }
          } else {
            debugPrint('[Publish limit] You have used $limit publishes this month. Upgrade for more.');
          }
        }
      } catch (e) {
        debugPrint('SCORM publish error: $e');
      }

      return outputPath;
    } catch (e) {
      debugPrint('[Error] Export failed: $e');
      return null;
    } finally {
      isExporting.value = false;
    }
  }
}
