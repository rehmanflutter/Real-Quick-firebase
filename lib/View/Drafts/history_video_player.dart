import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Plays history video from local path or network URL (for Firebase-synced videos).
class HistoryVideoPlayer extends StatefulWidget {
  final String pathOrUrl;
  final bool isNetworkUrl;

  const HistoryVideoPlayer({
    super.key,
    required this.pathOrUrl,
    this.isNetworkUrl = false,
  });

  @override
  State<HistoryVideoPlayer> createState() => _HistoryVideoPlayerState();
}

class _HistoryVideoPlayerState extends State<HistoryVideoPlayer> {
  VideoPlayerController? _controller;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      if (widget.isNetworkUrl) {
        _controller = VideoPlayerController.networkUrl(
          Uri.parse(widget.pathOrUrl),
        );
      } else {
        if (!File(widget.pathOrUrl).existsSync()) {
          setState(() => _errorMessage = 'Video file not found');
          return;
        }
        _controller = VideoPlayerController.file(File(widget.pathOrUrl));
      }
      await _controller!.initialize();
      if (mounted) {
        _controller!.play();
        _controller!.setLooping(false);
        _controller!.addListener(() => setState(() {}));
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        _controller?.dispose();
        _controller = null;
        setState(() => _errorMessage = 'Failed to play video');
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Play Video', style: TextStyle(color: Colors.white)),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.white.withOpacity(0.6),
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: TextStyle(color: Colors.white.withOpacity(0.9)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Go Back',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    final ar = _controller!.value.aspectRatio;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: ar > 0 && ar.isFinite ? ar : 16 / 9,
                child: VideoPlayer(_controller!),
              ),

              Positioned(
                top: 10,
                bottom: 10,
                left: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        iconSize: 48,
                        onPressed: () {
                          if (_controller!.value.isPlaying) {
                            _controller!.pause();
                          } else {
                            _controller!.play();
                          }
                          setState(() {});
                        },
                        icon: Icon(
                          _controller!.value.isPlaying
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled,
                          color: Colors.white,
                          size: 56,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
