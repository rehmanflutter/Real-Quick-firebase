import 'dart:convert';
import 'dart:io';
import 'package:e_learning/Model/history_video_model.dart';
import 'package:path_provider/path_provider.dart';

class LocalHistoryService {
  Future<File> _getFile(String userId) async {
    final dir = await getApplicationDocumentsDirectory();
    final uid = userId.isEmpty ? 'guest' : userId.replaceAll(RegExp(r'[^\w\-]'), '_');
    return File('${dir.path}/video_history_$uid.json');
  }

  Future<List<HistoryVideoModel>> loadHistory({String? userId}) async {
    try {
      final uid = userId ?? 'guest';
      final file = await _getFile(uid);
      if (!await file.exists()) return [];
      final content = await file.readAsString();
      final list = jsonDecode(content) as List<dynamic>?;
      if (list == null) return [];
      return list
          .map((e) => HistoryVideoModel.fromMap(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      return [];
    }
  }

  Future<void> saveToHistory(HistoryVideoModel video) async {
    try {
      final list = await loadHistory(userId: video.userId);
      list.insert(0, video);
      final deduped = <String, HistoryVideoModel>{};
      for (final v in list) {
        deduped[v.id] = v;
      }
      final sorted = deduped.values.toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final file = await _getFile(video.userId);
      await file.writeAsString(jsonEncode(
        sorted.map((e) => e.toMap()).toList(),
      ));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeFromHistory(String userId, String id) async {
    try {
      final list = await loadHistory(userId: userId);
      list.removeWhere((v) => v.id == id);
      final file = await _getFile(userId);
      await file.writeAsString(jsonEncode(
        list.map((e) => e.toMap()).toList(),
      ));
    } catch (e) {
      rethrow;
    }
  }
}
