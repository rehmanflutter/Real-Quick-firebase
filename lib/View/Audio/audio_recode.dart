import 'dart:math';
import 'package:flutter/material.dart';

class AudioRecorderBottomSheet extends StatefulWidget {
  final VoidCallback? onConfirm;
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
  int _seconds = 30;

  // Simulated waveform bar heights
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
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _seconds = 0;
    });
    widget.onReset?.call();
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Cancel button
              _CircleButton(
                icon: Icons.close,
                iconColor: Colors.white,
                backgroundColor: const Color(0xFF3A3A3C),
                onTap: () {
                  Navigator.pop(context);
                  widget.onCancel?.call();
                },
              ),

              // Mic icon with glow
              _AnimatedMicIcon(controller: _waveController),

              // Confirm button
              _CircleButton(
                icon: Icons.check,
                iconColor: Colors.white,
                backgroundColor: const Color(0xFF3A3A3C),
                onTap: () {
                  Navigator.pop(context);
                  widget.onConfirm?.call();
                },
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Waveform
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
                        color: const Color(0xFF34C759),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // Timer + Reset row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 44), // balance space for reset button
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

              // Reset button
              GestureDetector(
                onTap: _reset,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF6B35),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.replay,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// Animated pulsing mic icon
class _AnimatedMicIcon extends StatelessWidget {
  final AnimationController controller;

  const _AnimatedMicIcon({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final pulse = 0.9 + 0.1 * controller.value;
        return Transform.scale(
          scale: pulse,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF2E7D32),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF34C759).withOpacity(0.5 * controller.value),
                  blurRadius: 20,
                  spreadRadius: 6,
                ),
              ],
            ),
            child: const Icon(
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

// Reusable circle button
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

// // ─── Usage ───────────────────────────────────────────────
// void showAudioRecorder(BuildContext context) {
//   showModalBottomSheet(
//     context: context,
//     backgroundColor: Colors.transparent,
//     isScrollControlled: true,
//     builder: (_) => AudioRecorderBottomSheet(
//       onConfirm: () => debugPrint('Recording confirmed'),
//       onCancel: () => debugPrint('Recording cancelled'),
//       onReset: () => debugPrint('Recording reset'),
//     ),
//   );
// }