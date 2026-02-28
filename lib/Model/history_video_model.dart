class HistoryVideoModel {
  final String id;
  final String userId;
  final String title;
  final String downloadUrl;
  final String? localPath;
  final int durationSeconds;
  final int fileSizeBytes;
  final String? thumbnailUrl;
  final DateTime createdAt;
  final int videoClipsCount;
  final int audioTracksCount;
  final int captionsCount;

  HistoryVideoModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.downloadUrl,
    this.localPath,
    required this.durationSeconds,
    required this.fileSizeBytes,
    this.thumbnailUrl,
    required this.createdAt,
    this.videoClipsCount = 1,
    this.audioTracksCount = 0,
    this.captionsCount = 0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'title': title,
        'downloadUrl': downloadUrl,
        'localPath': localPath,
        'durationSeconds': durationSeconds,
        'fileSizeBytes': fileSizeBytes,
        'thumbnailUrl': thumbnailUrl,
        'createdAt': createdAt.millisecondsSinceEpoch,
        'videoClipsCount': videoClipsCount,
        'audioTracksCount': audioTracksCount,
        'captionsCount': captionsCount,
      };

  static HistoryVideoModel fromMap(Map<String, dynamic> map) => HistoryVideoModel(
        id: map['id'] as String? ?? '',
        userId: map['userId'] as String? ?? '',
        title: map['title'] as String? ?? 'Export',
        downloadUrl: map['downloadUrl'] as String? ?? '',
        localPath: map['localPath'] as String?,
        durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
        fileSizeBytes: (map['fileSizeBytes'] as num?)?.toInt() ?? 0,
        thumbnailUrl: map['thumbnailUrl'] as String?,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          (map['createdAt'] as num?)?.toInt() ?? 0,
        ),
        videoClipsCount: (map['videoClipsCount'] as num?)?.toInt() ?? 1,
        audioTracksCount: (map['audioTracksCount'] as num?)?.toInt() ?? 0,
        captionsCount: (map['captionsCount'] as num?)?.toInt() ?? 0,
      );

  String get compositionSummary {
    final parts = <String>[];
    if (videoClipsCount > 0) parts.add('$videoClipsCount clip${videoClipsCount > 1 ? 's' : ''}');
    if (audioTracksCount > 0) parts.add('$audioTracksCount audio');
    if (captionsCount > 0) parts.add('$captionsCount caption${captionsCount > 1 ? 's' : ''}');
    return parts.isEmpty ? '1 video' : parts.join(' • ');
  }

  String get durationFormatted {
    final h = durationSeconds ~/ 3600;
    final m = (durationSeconds % 3600) ~/ 60;
    final s = durationSeconds % 60;
    if (h > 0) {
      return '${h}h ${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String get fileSizeFormatted {
    if (fileSizeBytes < 1024) return '${fileSizeBytes}B';
    if (fileSizeBytes < 1024 * 1024) return '${(fileSizeBytes / 1024).toStringAsFixed(0)}KB';
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }

  String get dateFormatted {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[createdAt.month - 1]} ${createdAt.day}, ${createdAt.year}';
  }
}
