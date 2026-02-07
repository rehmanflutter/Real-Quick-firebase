import 'package:e_learning/Model/edit_feature_model.dart';
import 'package:e_learning/core/common/utils/app_images.dart';
import 'package:get/get.dart';

class EditVideoPageController extends GetxController {
  List editFeature = [
    EditFeatureModel(image: AppImages.trim, title: 'Trim'),
    EditFeatureModel(image: AppImages.deteled, title: 'Delete'),
    EditFeatureModel(image: AppImages.audio, title: 'Audio'),
    EditFeatureModel(image: AppImages.capction, title: 'Captions'),
    EditFeatureModel(image: AppImages.record, title: 'Record'),
    EditFeatureModel(image: AppImages.exports, title: 'Import'),
    EditFeatureModel(image: AppImages.aIVoiceover, title: 'AI voiceover'),
  ];
}
