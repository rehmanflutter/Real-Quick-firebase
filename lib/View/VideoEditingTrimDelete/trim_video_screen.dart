import 'dart:io';
import 'package:e_learning/core/common/utils/Themes/app_color.dart';
import 'package:e_learning/View/VideoEditingTrimDelete/widgets/trim_box_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_trimmer/video_trimmer.dart';

class TrimVideoScreen extends StatefulWidget {
  final String videoPath;
  final int videoIndex;
  final Function(String trimmedPath) onTrimmed;

  const TrimVideoScreen({
    super.key,
    required this.videoPath,
    required this.videoIndex,
    required this.onTrimmed,
  });

  @override
  State<TrimVideoScreen> createState() => _TrimVideoScreenState();
}

class _TrimVideoScreenState extends State<TrimVideoScreen> {
  final Trimmer _trimmer = Trimmer();
  double _startValue = 0.0;
  double _endValue = 1.0;
  bool _isPlaying = false;
  bool _isSaving = false;
  bool _isVideoLoaded = false;
  Duration? _videoDuration;

  String get _normalizedPath {
    final p = widget.videoPath;
    String path = p.startsWith('file://') ? p.replaceFirst('file://', '') : p;
    return File(path).absolute.path;
  }

  @override
  void initState() {
    super.initState();
    _loadVideo();
  }

  Future<void> _loadVideo() async {
    if (!mounted) return;
    final file = File(_normalizedPath);
    if (!file.existsSync()) return;
    await _trimmer.loadVideo(videoFile: file);
    if (!mounted) return;
    final dur = _trimmer.videoPlayerController?.value.duration;
    setState(() {
      _isVideoLoaded = true;
      _videoDuration = dur ?? const Duration(minutes: 10);
    });
  }

  @override
  void dispose() {
    _trimmer.dispose();
    super.dispose();
  }

  Future<String> _copyToPersistent(String sourcePath) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final subDir = Directory('${dir.path}/trimmed_videos');
      if (!await subDir.exists()) await subDir.create(recursive: true);
      final name = 'trimmed_${DateTime.now().millisecondsSinceEpoch}.mp4';
      final dest = File('${subDir.path}/$name');
      await File(sourcePath).copy(dest.path);
      return dest.absolute.path;
    } catch (e) {
      debugPrint('Copy trimmed video error: $e');
      return sourcePath;
    }
  }

  void _saveTrimmed() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    _trimmer.saveTrimmedVideo(
      startValue: _startValue,
      endValue: _endValue,
      onSave: (outputPath) async {
        if (!mounted) return;
        setState(() => _isSaving = false);
        if (outputPath != null && outputPath.isNotEmpty && File(outputPath).existsSync()) {
          final path = await _copyToPersistent(outputPath);
          if (mounted && File(path).existsSync()) {
            widget.onTrimmed(path);
            await Future.delayed(const Duration(milliseconds: 600));
            if (!mounted) return;
            Get.back(result: path);
            Get.snackbar('Done', 'Video trimmed', snackPosition: SnackPosition.BOTTOM);
          } else {
            if (mounted) Get.snackbar('Error', 'Failed to save trimmed video', snackPosition: SnackPosition.BOTTOM);
          }
        } else {
          Get.snackbar('Error', 'Failed to trim', snackPosition: SnackPosition.BOTTOM);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text('Trim Video', style: TextStyle(color: Colors.white)),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                ),
              ),
            )
          else ...[
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancel', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ),
            TextButton(
              onPressed: _saveTrimmed,
              child: const Text('Save Trim', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
      body: _isVideoLoaded
          ? Column(
              children: [
                if (_isSaving) const LinearProgressIndicator(backgroundColor: Colors.grey),
                Expanded(
                  child: VideoViewer(trimmer: _trimmer),
                ),
                TrimBoxWidget(
                  videoPath: _normalizedPath,
                  duration: _videoDuration ?? Duration.zero,
                  startValue: _startValue,
                  endValue: _endValue,
                  onStartChanged: (v) => setState(() {
                    _startValue = v;
                    if (_startValue >= _endValue) _endValue = (_startValue + 0.05).clamp(0.0, 1.0);
                  }),
                  onEndChanged: (v) => setState(() {
                    _endValue = v;
                    if (_endValue <= _startValue) _startValue = (_endValue - 0.05).clamp(0.0, 1.0);
                  }),
                ),
                IconButton(
                  iconSize: 56,
                  icon: Icon(
                    _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                    color: Colors.white,
                  ),
                  onPressed: () async {
                    final state = await _trimmer.videoPlaybackControl(
                      startValue: _startValue,
                      endValue: _endValue,
                    );
                    if (mounted) setState(() => _isPlaying = state);
                  },
                ),
                const SizedBox(height: 16),
              ],
            )
          : const Center(child: CircularProgressIndicator(color: Colors.white)),
    );
  }
}
