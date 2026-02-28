import 'package:flutter/material.dart';

/// Caption position on video: top, center, or bottom.
class CaptionModel {
  final String text;
  final String fontFamily;
  final Color color;
  final double fontSize;
  final String fontWeight;
  final double opacity;
  final double? startSeconds;
  final double? endSeconds;
  /// Position: 'top' | 'center' | 'bottom' - where caption appears on video
  final String position;

  CaptionModel({
    required this.text,
    this.fontFamily = 'Roboto',
    this.color = Colors.white,
    this.fontSize = 16,
    this.fontWeight = 'Regular',
    this.opacity = 1.0,
    this.startSeconds,
    this.endSeconds,
    this.position = 'bottom',
  });

  CaptionModel copyWith({
    String? text,
    String? fontFamily,
    Color? color,
    double? fontSize,
    String? fontWeight,
    double? opacity,
    double? startSeconds,
    double? endSeconds,
    String? position,
  }) {
    return CaptionModel(
      text: text ?? this.text,
      fontFamily: fontFamily ?? this.fontFamily,
      color: color ?? this.color,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      opacity: opacity ?? this.opacity,
      startSeconds: startSeconds ?? this.startSeconds,
      endSeconds: endSeconds ?? this.endSeconds,
      position: position ?? this.position,
    );
  }

  Map<String, dynamic> toJson() => {
        'text': text,
        'fontFamily': fontFamily,
        'color': color.value,
        'fontSize': fontSize,
        'fontWeight': fontWeight,
        'opacity': opacity,
        'startSeconds': startSeconds,
        'endSeconds': endSeconds,
        'position': position,
      };

  static CaptionModel fromJson(Map<String, dynamic> json) => CaptionModel(
        text: json['text'] as String? ?? '',
        fontFamily: json['fontFamily'] as String? ?? 'Roboto',
        color: Color(json['color'] as int? ?? 0xFFFFFFFF),
        fontSize: (json['fontSize'] as num?)?.toDouble() ?? 16,
        fontWeight: json['fontWeight'] as String? ?? 'Regular',
        opacity: (json['opacity'] as num?)?.toDouble() ?? 1.0,
        startSeconds: (json['startSeconds'] as num?)?.toDouble(),
        endSeconds: (json['endSeconds'] as num?)?.toDouble(),
        position: json['position'] as String? ?? 'bottom',
      );
}
