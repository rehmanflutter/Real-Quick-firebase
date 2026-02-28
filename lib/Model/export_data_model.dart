import 'package:e_learning/Model/caption_model.dart';

class ExportDataModel {
  final List<String> videoPaths;
  final List<String> audioPaths;
  final List<CaptionModel> captionItems;

  ExportDataModel({
    required this.videoPaths,
    required this.audioPaths,
    required this.captionItems,
  });

  bool get hasVideo => videoPaths.isNotEmpty;
  bool get hasAudio => audioPaths.isNotEmpty;
  bool get hasCaption => captionItems.isNotEmpty;
}
