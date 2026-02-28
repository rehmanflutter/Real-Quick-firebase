import 'dart:convert';
import 'dart:io';
import 'package:e_learning/Model/draft_model.dart';
import 'package:path_provider/path_provider.dart';

class LocalDraftsService {
  Future<File> _getFile(String userId) async {
    final dir = await getApplicationDocumentsDirectory();
    final uid = userId.isEmpty ? 'guest' : userId.replaceAll(RegExp(r'[^\w\-]'), '_');
    return File('${dir.path}/drafts_$uid.json');
  }

  Future<List<DraftModel>> loadDrafts({String? userId}) async {
    try {
      final uid = userId ?? 'guest';
      final file = await _getFile(uid);
      if (!await file.exists()) return [];
      final content = await file.readAsString();
      final list = jsonDecode(content) as List<dynamic>?;
      if (list == null) return [];
      return list
          .map((e) => DraftModel.fromMap(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (e) {
      return [];
    }
  }

  Future<void> saveDraft(DraftModel draft) async {
    try {
      final list = await loadDrafts(userId: draft.userId);
      final index = list.indexWhere((d) => d.id == draft.id);
      if (index >= 0) {
        list[index] = draft;
      } else {
        list.insert(0, draft);
      }
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      final file = await _getFile(draft.userId);
      await file.writeAsString(jsonEncode(list.map((e) => e.toMap()).toList()));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeDraft(String userId, String id) async {
    try {
      final list = await loadDrafts(userId: userId);
      list.removeWhere((v) => v.id == id);
      final file = await _getFile(userId);
      await file.writeAsString(jsonEncode(list.map((e) => e.toMap()).toList()));
    } catch (e) {
      rethrow;
    }
  }
}
