class PublishHistoryModel {
  final String id;
  final String userId;
  final String title;
  final String downloadUrl;
  final String scormType; // SCORM 1.2, 2004, AICC, xAPI, cmi5
  final List<String> recipientEmails;
  final DateTime createdAt;

  PublishHistoryModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.downloadUrl,
    this.scormType = 'SCORM 1.2',
    this.recipientEmails = const [],
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'title': title,
        'downloadUrl': downloadUrl,
        'scormType': scormType,
        'recipientEmails': recipientEmails,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  static PublishHistoryModel fromMap(Map<String, dynamic> map) =>
      PublishHistoryModel(
        id: map['id'] as String? ?? '',
        userId: map['userId'] as String? ?? '',
        title: map['title'] as String? ?? 'SCORM Export',
        downloadUrl: map['downloadUrl'] as String? ?? '',
        scormType: map['scormType'] as String? ?? 'SCORM 1.2',
        recipientEmails: (map['recipientEmails'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        createdAt: DateTime.fromMillisecondsSinceEpoch(
          (map['createdAt'] as num?)?.toInt() ?? 0,
        ),
      );
}
