import 'package:e_learning/Model/app_info_model.dart';
import 'package:get/get.dart';

class HomeController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    // Refresh appInfo from Firestore when home loads (idempotent)
    AppInfoModel.loadFromFirestore();
  }
}
