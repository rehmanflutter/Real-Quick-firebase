// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class AIVoiceoverController extends GetxController {
//   TextEditingController textController = TextEditingController();

//   RxInt selectedVoices = 1.obs;

//   List<String> voiceList = [
//     'All',
//     'Female',
//     'New',
//     'Trending',
//     'Male',
//     'Impact',
//     'Character',
//   ];
// }

// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;

// class VoiceModel {
//   final String voiceId;
//   final String name;
//   final String? gender;
//   final String? accent;
//   final String? previewUrl;
//   final String? category;

//   VoiceModel({
//     required this.voiceId,
//     required this.name,
//     this.gender,
//     this.accent,
//     this.previewUrl,
//     this.category,
//   });

//   factory VoiceModel.fromJson(Map<String, dynamic> json) {
//     final labels = json['labels'] as Map<String, dynamic>? ?? {};
//     return VoiceModel(
//       voiceId: json['voice_id'] ?? '',
//       name: json['name'] ?? 'Unknown',
//       gender: labels['gender'],
//       accent: labels['accent'],
//       previewUrl: json['preview_url'],
//       category: json['category'],
//     );
//   }
// }

// class AIVoiceoverController extends GetxController {
//   TextEditingController textController = TextEditingController();

//   RxInt selectedVoices = 0.obs;
//   RxInt selectedVoiceIndex = (-1).obs;
//   RxBool isLoading = false.obs;
//   RxString errorMessage = ''.obs;

//   RxList<VoiceModel> allVoices = <VoiceModel>[].obs;
//   RxList<VoiceModel> filteredVoices = <VoiceModel>[].obs;

//   final String _apiKey =
//       'sk_e87ee973a046c268b5887d968000e86f06ab1c146ed1277f'; // 🔑 put your key here

//   List<String> voiceList = ['All', 'Female', 'Male', 'New', 'Trending'];

//   @override
//   void onInit() {
//     super.onInit();
//     fetchVoices();
//   }

//   Future<void> fetchVoices() async {
//     isLoading.value = true;
//     errorMessage.value = '';
//     try {
//       final response = await http.get(
//         Uri.parse('https://api.elevenlabs.io/v1/voices'),
//         headers: {'xi-api-key': _apiKey},
//       );

//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         final List voices = data['voices'] ?? [];
//         allVoices.value = voices.map((v) => VoiceModel.fromJson(v)).toList();
//         filterVoices(0); // default: show All
//       } else {
//         errorMessage.value = 'Failed to load voices (${response.statusCode})';
//       }
//     } catch (e) {
//       errorMessage.value = 'Error: $e';
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   void filterVoices(int tabIndex) {
//     selectedVoices.value = tabIndex;
//     final filter = voiceList[tabIndex].toLowerCase();

//     if (filter == 'all') {
//       filteredVoices.value = allVoices;
//     } else {
//       filteredVoices.value = allVoices
//           .where((v) => v.gender?.toLowerCase() == filter)
//           .toList();
//     }
//   }

//   void searchVoices(String query) {
//     if (query.isEmpty) {
//       filterVoices(selectedVoices.value);
//       return;
//     }
//     filteredVoices.value = allVoices
//         .where((v) => v.name.toLowerCase().contains(query.toLowerCase()))
//         .toList();
//   }
// }
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:e_learning/Controller/AuthController/auth_controller.dart';
import 'package:e_learning/Model/app_info_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

class VoiceModel {
  final String voiceId;
  final String name;
  final String? gender;
  final String? accent;
  final String? previewUrl;
  final String? category;

  VoiceModel({
    required this.voiceId,
    required this.name,
    this.gender,
    this.accent,
    this.previewUrl,
    this.category,
  });

  factory VoiceModel.fromJson(Map<String, dynamic> json) {
    final labels = json['labels'] as Map<String, dynamic>? ?? {};
    return VoiceModel(
      voiceId: json['voice_id'] ?? '',
      name: json['name'] ?? 'Unknown',
      gender: labels['gender'],
      accent: labels['accent'],
      previewUrl: json['preview_url'],
      category: json['category'],
    );
  }
}

class AIVoiceoverController extends GetxController {
  TextEditingController textController = TextEditingController();
  TextEditingController searchController = TextEditingController();

  RxInt selectedVoices = 0.obs;
  RxInt selectedVoiceIndex = (-1).obs;
  RxBool isLoading = false.obs;
  RxString errorMessage = ''.obs;

  // 🔊 Audio
  final AudioPlayer _audioPlayer = AudioPlayer();
  RxString playingVoiceId = ''.obs;
  RxBool isPlaying = false.obs;
  RxBool isBuffering = false.obs;

  StreamSubscription? _playerSubscription;

  RxList<VoiceModel> allVoices = <VoiceModel>[].obs;
  RxList<VoiceModel> filteredVoices = <VoiceModel>[].obs;

  // 🔑 ElevenLabs API key from AppInfo (Firebase appInfo)
  String? get _apiKey => AppInfoModel.current?.elevenlabApi;

  List<String> voiceList = ['All', 'Female', 'Male', 'New', 'Trending'];

  @override
  void onInit() {
    super.onInit();
    fetchVoices();
    _listenToPlayer();
  }

  @override
  void onClose() {
    _playerSubscription?.cancel();
    _audioPlayer.stop();
    _audioPlayer.dispose();
    textController.dispose();
    searchController.dispose();
    super.onClose();
  }

  // ── Player State Listener ────────────────────────────────────────
  void _listenToPlayer() {
    _playerSubscription = _audioPlayer.playerStateStream.listen((state) {
      print(
        '🎵 Player state: ${state.processingState} | playing: ${state.playing}',
      );

      switch (state.processingState) {
        case ProcessingState.loading:
        case ProcessingState.buffering:
          isBuffering.value = true;
          isPlaying.value = false;
          break;
        case ProcessingState.ready:
          isBuffering.value = false;
          isPlaying.value = state.playing;
          break;
        case ProcessingState.completed:
          isBuffering.value = false;
          isPlaying.value = false;
          playingVoiceId.value = '';
          break;
        case ProcessingState.idle:
          isBuffering.value = false;
          isPlaying.value = false;
          break;
      }
    });
  }

  // ── Play Text from TextField with selected ElevenLabs voice ─────
  // If TextField is empty, plays default voice preview (previewUrl)
  Future<void> playVoicePreview(VoiceModel voice, {int voiceIndex = -1}) async {
    if (voiceIndex >= 0 && isVoiceLocked(voiceIndex)) {
      debugPrint('[Premium] Upgrade to Premium to use this voice.');
      return;
    }
    final text = textController.text.trim();

    try {
      // Same voice tapped → toggle pause/play
      if (playingVoiceId.value == voice.voiceId) {
        if (_audioPlayer.playing) {
          await _audioPlayer.pause();
          isPlaying.value = false;
        } else {
          await _audioPlayer.play();
          isPlaying.value = true;
        }
        return;
      }

      await _audioPlayer.stop();
      playingVoiceId.value = voice.voiceId;
      isBuffering.value = true;
      isPlaying.value = false;

      // Empty text → play default voice preview
      if (text.isEmpty) {
        if (voice.previewUrl != null && voice.previewUrl!.isNotEmpty) {
          await _audioPlayer.setUrl(voice.previewUrl!);
          await _audioPlayer.play();
        } else {
          debugPrint('[No Preview] No preview for ${voice.name}. Add text to hear this voice.');
          isBuffering.value = false;
          playingVoiceId.value = '';
        }
        return;
      }

      // ElevenLabs TTS: speak TextField text with this voice
      final key = _apiKey;
      if (key == null || key.isEmpty) {
        debugPrint('[Error] ElevenLabs API key not configured');
        return;
      }
      final uri = Uri.parse(
        'https://api.elevenlabs.io/v1/text-to-speech/${voice.voiceId}',
      );
      final body = jsonEncode({
        'text': text,
        'model_id': 'eleven_multilingual_v2',
      });
      final response = await http.post(
        uri,
        headers: {
          'xi-api-key': key,
          'Content-Type': 'application/json',
          'Accept': 'audio/mpeg',
        },
        body: body,
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        final err = response.body.length > 80
            ? '${response.body.substring(0, 80)}...'
            : response.body;
        throw Exception('TTS failed (${response.statusCode}): $err');
      }

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/tts_${voice.voiceId}_${DateTime.now().millisecondsSinceEpoch}.mp3');
      await file.writeAsBytes(response.bodyBytes);

      await _audioPlayer.setFilePath(file.path);
      await _audioPlayer.play();
    } catch (e, stack) {
      print('❌ TTS/Audio error: $e');
      print('Stack: $stack');
      isPlaying.value = false;
      isBuffering.value = false;
      playingVoiceId.value = '';
      debugPrint('[Playback Error] Could not speak: ${e.toString().length > 60 ? e.toString().substring(0, 60) + "..." : e}');
    }
  }

  // ── Fetch Voices ─────────────────────────────────────────────────
  Future<void> fetchVoices() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final key = _apiKey;
      if (key == null || key.isEmpty) {
        errorMessage.value = 'ElevenLabs API key not configured (check Firebase appInfo)';
        return;
      }
      print('🔄 Fetching voices...');
      final response = await http
          .get(
            Uri.parse('https://api.elevenlabs.io/v1/voices'),
            headers: {
              'xi-api-key': key,
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      print('✅ Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List voices = data['voices'] ?? [];
        if (voices.isEmpty) {
          errorMessage.value = 'No voices returned from API';
          return;
        }
        allVoices.value = voices.map((v) => VoiceModel.fromJson(v)).toList();
        filterVoices(0);
        print('🎙️ Loaded ${allVoices.length} voices');
      } else if (response.statusCode == 401) {
        errorMessage.value = 'Invalid API Key (401)';
      } else if (response.statusCode == 429) {
        errorMessage.value = 'Rate limit exceeded. Try again later.';
      } else {
        errorMessage.value = 'Failed to load voices (${response.statusCode})';
      }
    } on SocketException {
      errorMessage.value = 'No internet connection';
    } on TimeoutException {
      errorMessage.value = 'Request timed out.';
    } catch (e) {
      errorMessage.value = 'Error: $e';
    } finally {
      isLoading.value = false;
    }
  }

  void filterVoices(int tabIndex) {
    selectedVoices.value = tabIndex;
    final filter = voiceList[tabIndex].toLowerCase();
    if (filter == 'all' || filter == 'new' || filter == 'trending') {
      filteredVoices.value = List.from(allVoices);
    } else {
      filteredVoices.value = allVoices
          .where((v) => v.gender?.toLowerCase() == filter)
          .toList();
    }
  }

  void searchVoices(String query) {
    if (query.isEmpty) {
      filterVoices(selectedVoices.value);
      return;
    }
    filteredVoices.value = allVoices
        .where((v) => v.name.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  /// Free: 4 AI voices usable, Paid: full library. Show all, restrict use for free.
  static const freeVoiceLimit = 4;

  bool get isPremium =>
      Get.isRegistered<AuthController>()
          ? (Get.find<AuthController>().currentUser.value?.isPremium ?? false)
          : false;

  /// True if free user and voice index >= 4 (locked)
  bool isVoiceLocked(int index) => !isPremium && index >= freeVoiceLimit;

  /// Show all voices; free users can only use first 4
  List<VoiceModel> get displayVoices => filteredVoices;

  VoiceModel? get selectedVoice {
    if (selectedVoiceIndex.value >= 0 &&
        selectedVoiceIndex.value < filteredVoices.length) {
      return filteredVoices[selectedVoiceIndex.value];
    }
    return null;
  }

  /// Generates TTS from current text + selected voice, saves to app docs, returns file path.
  /// Returns null if no text, no voice selected, or API error.
  Future<String?> generateTTSAndSave() async {
    final text = textController.text.trim();
    if (text.isEmpty) {
      debugPrint('[Add Text] Add text for AI voiceover first');
      return null;
    }
    if (isVoiceLocked(selectedVoiceIndex.value)) {
      debugPrint('[Premium] Upgrade to Premium to use this voice.');
      return null;
    }
    final voice = selectedVoice;
    if (voice == null) {
      debugPrint('[Select Voice] Select an AI voice first');
      return null;
    }
    try {
      final uri = Uri.parse(
        'https://api.elevenlabs.io/v1/text-to-speech/${voice.voiceId}',
      );
      final body = jsonEncode({
        'text': text,
        'model_id': 'eleven_multilingual_v2',
      });
      final key = _apiKey;
      if (key == null || key.isEmpty) {
        debugPrint('[Error] ElevenLabs API key not configured');
        return null;
      }
      final response = await http.post(
        uri,
        headers: {
          'xi-api-key': key,
          'Content-Type': 'application/json',
          'Accept': 'audio/mpeg',
        },
        body: body,
      ).timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        debugPrint('[Error] Could not generate audio (${response.statusCode})');
        return null;
      }
      final dir = await getApplicationDocumentsDirectory();
      final saveDir = Directory('${dir.path}/ai_voiceover');
      if (!await saveDir.exists()) await saveDir.create(recursive: true);
      final path = '${saveDir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.mp3';
      final file = File(path);
      await file.writeAsBytes(response.bodyBytes);
      return file.absolute.path;
    } catch (e) {
      debugPrint('[Error] Failed to generate: ${e.toString().length > 50 ? e.toString().substring(0, 50) + "..." : e}');
      return null;
    }
  }
}
