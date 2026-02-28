import 'package:e_learning/Model/caption_model.dart';

/// Draft = work-in-progress composition saved when user leaves Edit screen (e.g. back).
/// Stored at users/{userId}/drafts/{id} in Firestore and locally.
class DraftModel {
  final String id;
  final String userId;
  final String title;
  final List<String> videoPaths;
  final List<String> audioPaths;
  final List<CaptionModel> captionItems;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? thumbnailPath;

  DraftModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.videoPaths,
    required this.audioPaths,
    required this.captionItems,
    required this.createdAt,
    required this.updatedAt,
    this.thumbnailPath,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'title': title,
        'videoPaths': videoPaths,
        'audioPaths': audioPaths,
        'captionItems': captionItems.map((c) => c.toJson()).toList(),
        'createdAt': createdAt.millisecondsSinceEpoch,
        'updatedAt': updatedAt.millisecondsSinceEpoch,
        'thumbnailPath': thumbnailPath,
      };

  static DraftModel fromMap(Map<String, dynamic> map) {
    final captionList = map['captionItems'] as List<dynamic>? ?? [];
    return DraftModel(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? 'Draft',
      videoPaths: List<String>.from(map['videoPaths'] as List<dynamic>? ?? []),
      audioPaths: List<String>.from(map['audioPaths'] as List<dynamic>? ?? []),
      captionItems: captionList
          .map((e) => CaptionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (map['createdAt'] as num?)?.toInt() ?? 0,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        (map['updatedAt'] as num?)?.toInt() ?? 0,
      ),
      thumbnailPath: map['thumbnailPath'] as String?,
    );
  }

  String get dateFormatted {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[updatedAt.month - 1]} ${updatedAt.day}, ${updatedAt.year}';
  }

  String get compositionSummary {
    final parts = <String>[];
    if (videoPaths.isNotEmpty) parts.add('${videoPaths.length} clip${videoPaths.length > 1 ? 's' : ''}');
    if (audioPaths.isNotEmpty) parts.add('${audioPaths.length} audio');
    if (captionItems.isNotEmpty) parts.add('${captionItems.length} caption${captionItems.length > 1 ? 's' : ''}');
    return parts.isEmpty ? 'Empty draft' : parts.join(' • ');
  }
}
