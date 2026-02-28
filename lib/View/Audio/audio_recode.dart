import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_sound_record/flutter_sound_record.dart';

/// Bottom sheet: tap center (mic) to START recording, tap right (check) to STOP and add to audio list.
class AudioRecorderBottomSheet extends StatefulWidget {
  final void Function(String? path)? onConfirm;
  final VoidCallback? onCancel;
  final VoidCallback? onReset;

  const AudioRecorderBottomSheet({
    Key? key,
    this.onConfirm,
    this.onCancel,
    this.onReset,
  }) : super(key: key);

  @override
  State<AudioRecorderBottomSheet> createState() =>
      _AudioRecorderBottomSheetState();
}

class _AudioRecorderBottomSheetState extends State<AudioRecorderBottomSheet>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  int _seconds = 0;
  final FlutterSoundRecord _record = FlutterSoundRecord();
  Timer? _timer;
  bool _isRecording = false;
  bool _permissionDenied = false;
  bool _recordingFailed = false;
  bool _isStopping = false;
  bool _permissionChecked = false;
  String? _recordingPath;

  final List<double> _barHeights = List.generate(
    40,
    (i) => 0.2 + Random().nextDouble() * 0.8,
  );

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _permissionChecked = true;
        _permissionDenied = false;
      });
    });
  }

  Future<String> _getRecordingPath() async {
    final dir = await getTemporaryDirectory();
    return '${dir.path}/audio_rec_${DateTime.now().millisecondsSinceEpoch}.m4a';
  }

  Future<void> _startRecording() async {
    if (_isStopping || _isRecording) return;
    if (_permissionDenied) return;
    final hasPermission = await _record.hasPermission();
    if (!hasPermission) {
      if (mounted) setState(() => _permissionDenied = true);
      return;
    }
    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    for (int attempt = 0; attempt < 2; attempt++) {
      try {
        final path = await _getRecordingPath();
        await _record.start(path: path, encoder: AudioEncoder.AAC);
        if (!mounted) return;
        setState(() {
          _recordingPath = path;
          _isRecording = true;
          _recordingFailed = false;
          _seconds = 0;
        });
        _timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (!mounted) return;
          setState(() => _seconds++);
        });
        return;
      } catch (e) {
        if (kDebugMode) {
          debugPrint('AudioRecorderBottomSheet start attempt ${attempt + 1} error: $e');
        }
        if (attempt == 0) {
          await Future.delayed(const Duration(milliseconds: 400));
          if (!mounted) return;
        } else if (mounted) {
          setState(() {
            _isRecording = false;
            _recordingFailed = true;
          });
        }
      }
    }
  }

  Future<String?> _stopRecording() async {
    if (!_isRecording) return null;
    _isStopping = true;
    _timer?.cancel();
    _timer = null;
    final savedPath = _recordingPath;
    try {
      final path = await _record.stop();
      return path ?? savedPath;
    } catch (_) {
      return savedPath;
    } finally {
      _recordingPath = null;
      if (mounted) {
        setState(() {
          _isRecording = false;
          _isStopping = false;
        });
      }
    }
  }

  Future<void> _cancelRecording() async {
    if (!_isRecording) return;
    _timer?.cancel();
    _timer = null;
    _recordingPath = null;
    try {
      await _record.stop();
    } catch (_) {}
    if (mounted) {
      setState(() {
        _isRecording = false;
        _seconds = 0;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _record.dispose();
    _waveController.dispose();
    super.dispose();
  }

  void _reset() {
    widget.onReset?.call();
    setState(() {
      _recordingFailed = false;
      _permissionDenied = false;
    });
    _cancelRecording().then((_) {
      if (!mounted) return;
      setState(() {
        _permissionChecked = true;
        _permissionDenied = false;
      });
    });
  }

  Future<void> _onStopAndSave() async {
    if (!_isRecording) {
      Navigator.pop(context);
      widget.onConfirm?.call(null);
      return;
    }
    final path = await _stopRecording();
    if (!mounted) return;
    Navigator.pop(context);
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      widget.onConfirm?.call(path);
    } else {
      widget.onConfirm?.call(null);
    }
  }

  void _onCancel() async {
    await _cancelRecording();
    if (!mounted) return;
    Navigator.pop(context);
    widget.onCancel?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_permissionDenied) ...[
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Microphone access is required. Tap Reset to try again.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ],
          if (_recordingFailed) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Recording couldn\'t start. Tap Reset to try again.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.orange.shade200,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          if (!_permissionDenied && !_recordingFailed && !_isRecording && _permissionChecked) ...[
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Tap mic to start recording',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ],
          if (_isRecording) ...[
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text(
                'Recording… Tap ✓ to stop and add to list',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF34C759), fontSize: 14),
              ),
            ),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _CircleButton(
                icon: Icons.close,
                iconColor: Colors.white,
                backgroundColor: const Color(0xFF3A3A3C),
                onTap: _onCancel,
              ),
              GestureDetector(
                onTap: _isRecording ? null : _onTapMic,
                child: _AnimatedMicIcon(
                  controller: _waveController,
                  isRecording: _isRecording,
                ),
              ),
              _CircleButton(
                icon: Icons.check,
                iconColor: Colors.white,
                backgroundColor: _isRecording
                    ? const Color(0xFF34C759)
                    : const Color(0xFF3A3A3C),
                onTap: _onStopAndSave,
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 60,
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (context, _) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: List.generate(_barHeights.length, (index) {
                    final animOffset = sin(
                      (_waveController.value * 2 * pi) +
                          (index * pi / _barHeights.length),
                    );
                    final height = 8 +
                        (_barHeights[index] * 44) * (0.5 + 0.5 * animOffset);
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      width: 3,
                      height: height.clamp(6.0, 52.0),
                      decoration: BoxDecoration(
                        color: _isRecording
                            ? const Color(0xFF34C759)
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 44),
              Expanded(
                child: Center(
                  child: Text(
                    '00:${_seconds.toString().padLeft(2, '0')} sec',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: (_isRecording || _recordingFailed || _permissionDenied)
                        ? _reset
                        : null,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: (_isRecording ||
                                _recordingFailed ||
                                _permissionDenied)
                            ? const Color(0xFFFF6B35)
                            : const Color(0xFF3A3A3C),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.replay,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                  if (_recordingFailed || _permissionDenied)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Reset',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _onTapMic() {
    if (_permissionDenied || _recordingFailed) return;
    _startRecording();
  }
}

class _AnimatedMicIcon extends StatelessWidget {
  final AnimationController controller;
  final bool isRecording;

  const _AnimatedMicIcon({
    required this.controller,
    this.isRecording = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final pulse = isRecording ? (0.95 + 0.1 * controller.value) : 1.0;
        return Transform.scale(
          scale: pulse,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isRecording
                  ? const Color(0xFFB71C1C)
                  : const Color(0xFF2E7D32),
              boxShadow: [
                BoxShadow(
                  color: (isRecording ? Colors.red : const Color(0xFF34C759))
                      .withOpacity(0.5 * controller.value),
                  blurRadius: 20,
                  spreadRadius: 6,
                ),
              ],
            ),
            child: Icon(
              Icons.mic,
              color: Colors.white,
              size: 30,
            ),
          ),
        );
      },
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _CircleButton({
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withOpacity(0.2),
            width: 1.5,
          ),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
    );
  }
}
