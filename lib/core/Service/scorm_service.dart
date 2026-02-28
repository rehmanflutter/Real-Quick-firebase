import 'dart:io';
import 'package:archive/archive.dart';
import 'package:e_learning/Model/caption_model.dart';
import 'package:path_provider/path_provider.dart';

/// Generates SCORM-compliant ZIP packages.
class ScormService {
  /// Build SCORM ZIP from video path (already combined with audio + captions).
  /// [outputVideoPath] - path to the final MP4 (video+audio+captions burned)
  /// [scormType] - SCORM 1.2, SCORM 2004, AICC, xAPI, cmi5
  static Future<String?> buildScormZip({
    required String outputVideoPath,
    required String scormType,
    String title = 'E-Learning Course',
    List<CaptionModel>? captions,
  }) async {
    final videoFile = File(outputVideoPath);
    if (!await videoFile.exists()) return null;

    final dir = await getApplicationDocumentsDirectory();
    final scormDir = Directory('${dir.path}/SCORM_${DateTime.now().millisecondsSinceEpoch}');
    await scormDir.create(recursive: true);

    try {
      // Copy video as index.mp4 (video+audio+captions burned in)
      final indexVideo = File('${scormDir.path}/index.mp4');
      await videoFile.copy(indexVideo.path);

      // Generate captions VTT if provided (for optional track in HTML player)
      if (captions != null && captions.isNotEmpty) {
        final vttContent = _buildVtt(captions);
        await File('${scormDir.path}/captions.vtt').writeAsString(vttContent);
      }

      // HTML player so opening the ZIP shows video with captions
      final hasVtt = captions != null && captions.isNotEmpty;
      final htmlContent = _buildIndexHtml(hasVtt);
      await File('${scormDir.path}/index.html').writeAsString(htmlContent);

      // Generate imsmanifest.xml based on type
      final manifest = _buildManifest(scormType, title);
      await File('${scormDir.path}/imsmanifest.xml').writeAsString(manifest);

      // Create ZIP
      final archive = Archive();
      for (final entity in scormDir.listSync(recursive: true)) {
        if (entity is File) {
          final path = entity.path.replaceFirst('${scormDir.path}/', '');
          archive.addFile(ArchiveFile(path, entity.lengthSync(), entity.readAsBytesSync()));
        }
      }

      final scormLabel = scormType.replaceAll(' ', '_');
      final zipPath = '${dir.path}/ElearningExports/${_sanitize(title)}_${scormLabel}_${DateTime.now().millisecondsSinceEpoch}.zip';
      final zipDir = Directory(File(zipPath).parent.path);
      if (!await zipDir.exists()) await zipDir.create(recursive: true);

      final zipFile = File(zipPath);
      await zipFile.writeAsBytes(ZipEncoder().encode(archive));

      return zipPath;
    } finally {
      try {
        await scormDir.delete(recursive: true);
      } catch (_) {}
    }
  }

  static String _sanitize(String s) =>
      s.replaceAll(RegExp(r'[^\w\-]'), '_').replaceAll(RegExp(r'_+'), '_');

  static String _buildIndexHtml(bool hasCaptions) {
    final trackTag = hasCaptions
        ? '<track kind="captions" src="captions.vtt" srclang="en" label="English" default>'
        : '';
    return '''<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>E-Learning Video</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body { min-height: 100vh; background: #111; display: flex; align-items: center; justify-content: center; }
    video { max-width: 100%; max-height: 100vh; width: auto; height: auto; }
  </style>
</head>
<body>
  <video controls playsinline preload="metadata" src="index.mp4">
    $trackTag
    Your browser does not support the video tag.
  </video>
</body>
</html>''';
  }

  static String _buildVtt(List<CaptionModel> captions) {
    final buffer = StringBuffer('WEBVTT\n\n');
    for (var i = 0; i < captions.length; i++) {
      final c = captions[i];
      final start = c.startSeconds ?? i * 3.0;
      final end = c.endSeconds ?? start + 2.0;
      buffer.writeln('${_formatVttTime(start)} --> ${_formatVttTime(end)}');
      buffer.writeln(c.text);
      buffer.writeln();
    }
    return buffer.toString();
  }

  static String _formatVttTime(double sec) {
    final h = (sec ~/ 3600).toString().padLeft(2, '0');
    final m = ((sec % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).floor().toString().padLeft(2, '0');
    final ms = ((sec % 1) * 1000).floor().toString().padLeft(3, '0');
    return '$h:$m:$s.$ms';
  }

  static String _buildManifest(String scormType, String title) {
    final id = 'Elearning_${DateTime.now().millisecondsSinceEpoch}';
    if (scormType.contains('2004')) {
      return '''<?xml version="1.0" encoding="UTF-8"?>
<manifest identifier="$id" version="2004 4th Edition"
  xmlns="http://www.imsproject.org/xsd/imscp_v1p1"
  xmlns:adlcp="http://www.adlnet.org/xsd/adlcp_v1p3"
  xmlns:imsmd="http://www.imsglobal.org/xsd/imsmd_v1p2">
  <metadata><schema>ADL SCORM</schema><schemaversion>2004 4th Edition</schemaversion></metadata>
  <organizations default="org1"><organization identifier="org1">
    <title>$title</title>
    <item identifier="item1" isvisible="true" identifierref="res1"><title>$title</title></item>
  </organization></organizations>
  <resources>
    <resource identifier="res1" type="webcontent" adlcp:scormType="sco" href="index.html">
      <file href="index.mp4"/>
    </resource>
  </resources>
</manifest>''';
    }
    if (scormType.toUpperCase().contains('AICC')) {
      return '''<?xml version="1.0" encoding="UTF-8"?>
<manifest identifier="$id" version="1.2"
  xmlns="http://www.imsproject.org/xsd/imscp_v1p1"
  xmlns:adlcp="http://www.adlnet.org/xsd/adlcp_v1p2">
  <metadata><schema>ADL SCORM</schema><schemaversion>AICC</schemaversion></metadata>
  <organizations default="org1"><organization identifier="org1">
    <title>$title</title>
    <item identifier="item1" identifierref="res1" isvisible="true"><title>$title</title></item>
  </organization></organizations>
  <resources>
    <resource identifier="res1" type="webcontent" adlcp:scormType="sco" href="index.mp4">
      <file href="index.mp4"/>
    </resource>
  </resources>
</manifest>''';
    }
    if (scormType.toLowerCase().contains('xapi') || scormType.toLowerCase().contains('cmi5')) {
      return '''<?xml version="1.0" encoding="UTF-8"?>
<manifest identifier="$id" version="1.2"
  xmlns="http://www.imsproject.org/xsd/imscp_v1p1"
  xmlns:adlcp="http://www.adlnet.org/xsd/adlcp_v1p2">
  <metadata><schema>ADL SCORM</schema><schemaversion>${scormType.toUpperCase()}</schemaversion></metadata>
  <organizations default="org1"><organization identifier="org1">
    <title>$title</title>
    <item identifier="item1" identifierref="res1" isvisible="true"><title>$title</title></item>
  </organization></organizations>
  <resources>
    <resource identifier="res1" type="webcontent" adlcp:scormType="sco" href="index.mp4">
      <file href="index.mp4"/>
    </resource>
  </resources>
</manifest>''';
    }
    // SCORM 1.2 (default)
    return '''<?xml version="1.0" encoding="UTF-8"?>
<manifest identifier="$id" version="1.2"
  xmlns="http://www.imsproject.org/xsd/imscp_v1p1"
  xmlns:adlcp="http://www.adlnet.org/xsd/adlcp_v1p2"
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xsi:schemaLocation="http://www.imsproject.org/xsd/imscp_v1p1 imscp_v1p1.xsd">
  <metadata><schema>ADL SCORM</schema><schemaversion>1.2</schemaversion></metadata>
  <organizations default="org1"><organization identifier="org1">
    <title>$title</title>
    <item identifier="item1" identifierref="res1" isvisible="true"><title>$title</title></item>
  </organization></organizations>
  <resources>
    <resource identifier="res1" type="webcontent" adlcp:scormType="sco" href="index.mp4">
      <file href="index.mp4"/>
    </resource>
  </resources>
</manifest>''';
  }
}
