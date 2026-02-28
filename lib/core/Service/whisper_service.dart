import 'dart:convert';
import 'dart:io';
import 'package:e_learning/Model/app_info_model.dart';
import 'package:e_learning/Model/caption_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

/// OpenAI Whisper API for auto-caption generation.
class WhisperService {
  static const _baseUrl = 'https://api.openai.com/v1/audio/transcriptions';

  /// Transcribe audio/video file and return timed captions.
  /// [filePath] - path to audio (mp3, wav, m4a) or video (mp4, etc.)
  /// [isPremium] - if true, use stylized defaults; else standard
  static Future<List<CaptionModel>> transcribe({
    required String filePath,
    required bool isPremium,
  }) async {
    final key = AppInfoModel.current?.wishperApi;
    if (key == null || key.isEmpty) {
      throw Exception('OpenAI/Whisper API key not set. Check Firebase appInfo (wishperApi).');
    }

    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('File not found');
    }
    if (await file.length() > 25 * 1024 * 1024) {
      throw Exception('File too large (max 25MB for Whisper)');
    }

    final request = http.MultipartRequest('POST', Uri.parse(_baseUrl))
      ..headers['Authorization'] = 'Bearer $key'
      ..fields['model'] = 'whisper-1'
      ..fields['response_format'] = 'verbose_json'
      ..files.add(await http.MultipartFile.fromPath('file', filePath));

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode != 200) {
      String errMsg = response.body;
      try {
        final body = jsonDecode(response.body);
        errMsg = body['error']?['message'] ?? errMsg;
      } catch (_) {}
      throw Exception(errMsg);
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    var segments = data['segments'] as List<dynamic>? ?? [];

    if (segments.isEmpty) {
      final text = (data['text'] as String? ?? '').trim();
      if (text.isNotEmpty) {
        segments = [{'text': text, 'start': 0.0, 'end': 5.0}];
      }
    }

    final defaultColor = isPremium ? const Color(0xFFFFD700) : Colors.white;
    const defaultFont = 'Roboto';
    const defaultSize = 16.0;

    return segments
        .map((s) {
          final map = s as Map<String, dynamic>;
          final text = (map['text'] as String? ?? '').trim();
          if (text.isEmpty) return null;
          final start = (map['start'] as num?)?.toDouble();
          final end = (map['end'] as num?)?.toDouble();
          return CaptionModel(
            text: text,
            fontFamily: defaultFont,
            color: defaultColor,
            fontSize: defaultSize,
            fontWeight: 'Regular',
            opacity: 1.0,
            startSeconds: start,
            endSeconds: end,
          );
        })
        .whereType<CaptionModel>()
        .toList();
  }
}
