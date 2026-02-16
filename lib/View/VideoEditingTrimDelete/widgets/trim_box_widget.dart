import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get_thumbnail_video/video_thumbnail.dart';
import 'package:path_provider/path_provider.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class TrimBoxWidget extends StatelessWidget {
  final String videoPath;
  final Duration duration;
  final double startValue;
  final double endValue;
  final ValueChanged<double> onStartChanged;
  final ValueChanged<double> onEndChanged;

  const TrimBoxWidget({
    super.key,
    required this.videoPath,
    required this.duration,
    required this.startValue,
    required this.endValue,
    required this.onStartChanged,
    required this.onEndChanged,
  });

  String _formatDuration(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final totalMs = duration.inMilliseconds;
    final startMs = totalMs > 0 ? (startValue * totalMs).round() : 0;
    final endMs = totalMs > 0 ? (endValue * totalMs).round() : totalMs;
    final path = videoPath.startsWith('file://')
        ? videoPath.replaceFirst('file://', '')
        : File(videoPath).absolute.path;

    return Container(
      // color: Colors.amber,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_formatDuration(Duration(milliseconds: startMs)),
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
              Text(_formatDuration(Duration(milliseconds: endMs)),
                  style: const TextStyle(color: Colors.white, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: LayoutBuilder(
              builder: (ctx, constraints) {
                return Stack(
                  children: [
                    _FilmstripRow(videoPath: path, durationMs: totalMs, thumbCount: 10),
                    _TrimSelectionOverlay(
                      width: constraints.maxWidth,
                      startValue: startValue,
                      endValue: endValue,
                      onStartChanged: (v) {
                        onStartChanged(v);
                        if (v >= endValue) onEndChanged((v + 0.05).clamp(0.0, 1.0));
                      },
                      onEndChanged: (v) {
                        onEndChanged(v);
                        if (v <= startValue) onStartChanged((v - 0.05).clamp(0.0, 1.0));
                      },
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilmstripRow extends StatefulWidget {
  final String videoPath;
  final int durationMs;
  final int thumbCount;

  const _FilmstripRow({required this.videoPath, required this.durationMs, required this.thumbCount});

  @override
  State<_FilmstripRow> createState() => _FilmstripRowState();
}

class _FilmstripRowState extends State<_FilmstripRow> {
  final Map<int, String?> _paths = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.durationMs <= 0) return;
    try {
      final dir = (await getTemporaryDirectory()).path;
      for (int i = 0; i < widget.thumbCount; i++) {
        final timeMs = (i / (widget.thumbCount - 1)) * widget.durationMs;
        final r = await VideoThumbnail.thumbnailFile(
          video: widget.videoPath,
          thumbnailPath: dir,
          maxHeight: 100,
          quality: 40,
          timeMs: timeMs.round(),
        );
        if (mounted) _paths[i] = r.path;
      }
      if (mounted) setState(() {});
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        color: Colors.grey.shade900,
        child: Row(
          children: List.generate(widget.thumbCount, (i) {
            final p = _paths[i];
            return Expanded(
              child: p != null && File(p).existsSync()
                  ? Image.file(File(p), fit: BoxFit.cover)
                  : Container(color: Colors.grey.shade800),
            );
          }),
        ),
      ),
    );
  }
}

class _TrimSelectionOverlay extends StatelessWidget {
  final double width;
  final double startValue;
  final double endValue;
  final ValueChanged<double> onStartChanged;
  final ValueChanged<double> onEndChanged;

  const _TrimSelectionOverlay({
    required this.width,
    required this.startValue,
    required this.endValue,
    required this.onStartChanged,
    required this.onEndChanged,
  });

  @override
  Widget build(BuildContext context) {
    const hw = 20.0;
    final left = (startValue * (width - 2 * hw)) + hw;
    final right = (endValue * (width - 2 * hw)) + hw;

    return Positioned.fill(
      child: Stack(
        children: [
          Positioned(
            left: left - 2,
            right: width - right - 2,
            top: 0,
            bottom: 0,
            child: Container(
              height: 6.h,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.amber, width: 4),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
          _Handle(
            left: left - hw / 2,
            width: width,
            hw: hw,
            onDrag: (dx) {
              final v = ((left + dx) - hw) / (width - 2 * hw);
              onStartChanged(v.clamp(0.0, 1.0));
            },
          ),
          _Handle(
            left: right - hw / 2,
            width: width,
            hw: hw,
            onDrag: (dx) {
              final v = ((right + dx) - hw) / (width - 2 * hw);
              onEndChanged(v.clamp(0.0, 1.0));
            },
          ),
        ],
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  final double left;
  final double width;
  final double hw;
  final ValueChanged<double> onDrag;

  const _Handle({required this.left, required this.width, required this.hw, required this.onDrag});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left - 5,
      top: 0,
      bottom: 0,
      child: GestureDetector(
        onHorizontalDragUpdate: (d) => onDrag(d.delta.dx),
        child: Center(
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.orange,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
        ),
      ),
    );
  }
}
