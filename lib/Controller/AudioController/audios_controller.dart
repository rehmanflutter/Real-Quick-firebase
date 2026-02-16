import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';

class AudiosController extends GetxController{


Future<String?> pickAudio() async {
  try {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.audio, 
      allowMultiple: false,  
    );

    if (result != null && result.files.isNotEmpty) {
      String? filePath = result.files.single.path;
      print('Audio picked: $filePath');
      return filePath; // Returns the audio file path  
    } else {
      print('No audio selected');
      return null;
    }
  } catch (e) {
    print('Error picking audio: $e');
    return null;
  }
}


}