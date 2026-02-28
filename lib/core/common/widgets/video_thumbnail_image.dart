import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';

/// Shows video thumbnail from local path or network URL. Uses placeholder while loading.
class VideoThumbnailImage extends StatefulWidget {
  final String? videoPath;
  final String? imageUrl;
  final String? thumbnailFilePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const VideoThumbnailImage({
    super.key,
    this.videoPath,
    this.imageUrl,
    this.thumbnailFilePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  State<VideoThumbnailImage> createState() => _VideoThumbnailImageState();
}

class _VideoThumbnailImageState extends State<VideoThumbnailImage> {
  String? _loadedPath;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant VideoThumbnailImage oldWidget) {
    if (oldWidget.videoPath != widget.videoPath ||
        oldWidget.thumbnailFilePath != widget.thumbnailFilePath) {
      _loadedPath = null;
      _failed = false;
      _load();
    }
    super.didUpdateWidget(oldWidget);
  }

  Future<void> _load() async {
    if (widget.thumbnailFilePath != null) {
      final f = File(widget.thumbnailFilePath!);
      if (await f.exists()) {
        if (mounted) {
          setState(() => _loadedPath = widget.thumbnailFilePath);
        }
        return;
      }
    }
    final path = widget.videoPath;
    if (path == null || path.isEmpty || !File(path).existsSync()) return;
    try {
      final dir = await getTemporaryDirectory();
      final out = await VideoThumbnail.thumbnailFile(
        video: path,
        thumbnailPath: dir.path,
        maxWidth: 400,
        quality: 60,
        timeMs: 0,
      );
      if (mounted) {
        setState(() => _loadedPath = out.path);
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (widget.imageUrl != null && widget.imageUrl!.isNotEmpty) {
      child = Image.network(
        widget.imageUrl!,
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    } else if (_loadedPath != null && File(_loadedPath!).existsSync()) {
      child = Image.file(
        File(_loadedPath!),
        width: widget.width,
        height: widget.height,
        fit: widget.fit,
      );
    } else if (!_failed && widget.videoPath != null) {
      child = _placeholder();
    } else {
      child = _placeholder();
    }
    if (widget.borderRadius != null) {
      child = ClipRRect(
        borderRadius: widget.borderRadius!,
        child: child,
      );
    }
    return child;
  }

  Widget _placeholder() {
    return Container(
      width: widget.width,
      height: widget.height,
      color: Colors.grey.shade700,
      child: Icon(Icons.videocam, color: Colors.grey.shade500, size: 32),
    );
  }
}
