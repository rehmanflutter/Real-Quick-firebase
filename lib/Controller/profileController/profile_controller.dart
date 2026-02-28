// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:responsive_sizer/responsive_sizer.dart';

// class ProfileController extends GetxController {
//   // RxString name = 'john'.obs;

//   TextEditingController nameController = TextEditingController(text: 'john');
//   final FocusNode nameFocusNode = FocusNode();
//   RxString name = 'john'.obs;

//   @override
//   void onInit() {
//     super.onInit();

//     // 👇 sync TextField → RxString
//     nameController.addListener(() {
//       name.value = nameController.text;
//     });
//   }

//   @override
//   void onClose() {
//     nameController.dispose();
//     nameFocusNode.dispose();
//     super.onClose();
//   }

//   final ImagePicker _picker = ImagePicker();

//   Rx<File?> profileImage = Rx<File?>(null);

//   Future<void> pickImage(ImageSource source) async {
//     final XFile? image = await _picker.pickImage(
//       source: source,
//       imageQuality: 80,
//     );

//     if (image != null) {
//       profileImage.value = File(image.path);
//     }
//   }

//   void imageFromGallery() {
//     pickImage(ImageSource.gallery);
//   }

//   Widget _pickerTile({
//     required IconData icon,
//     required String title,
//     required VoidCallback onTap,
//   }) {
//     return ListTile(leading: Icon(icon), title: Text(title), onTap: onTap);
//   }
// }
import 'dart:io';
import 'package:e_learning/Controller/AuthController/auth_controller.dart';
import 'package:e_learning/core/Service/firestore_service.dart';
import 'package:e_learning/core/Service/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class ProfileController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();
  final AuthController _authController = Get.find<AuthController>();

  // ── Controllers ──
  final TextEditingController nameController = TextEditingController();
  final FocusNode nameFocusNode = FocusNode();

  // ── Observable Variables ──
  RxString name = ''.obs;
  RxString email = ''.obs;
  Rx<File?> profileImage = Rx<File?>(null);
  RxString profileImageUrl = ''.obs;
  RxBool isLoading = false.obs;
  RxBool isUploading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUserData();
    _setupNameListener();
  }

  // ── Load User Data ──
  void _loadUserData() {
    final user = _authController.currentUser.value;
    if (user != null) {
      name.value = user.name;
      email.value = user.email;
      profileImageUrl.value = user.profileImage ?? '';
      nameController.text = user.name;
    }
  }

  // ── Listen to Name Changes ──
  void _setupNameListener() {
    nameFocusNode.addListener(() {
      if (!nameFocusNode.hasFocus) {
        // User finished editing name
        if (nameController.text.trim() != name.value) {
          updateName(nameController.text.trim());
        }
      }
    });
  }

  // ── Pick Image from Gallery ──
  Future<void> imageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (image != null) {
        profileImage.value = File(image.path);
        await _uploadProfileImage();
      }
    } catch (e) {
      debugPrint('[Error] Failed to pick image: $e');
    }
  }

  // ── Upload Profile Image to Firebase Storage ──
  Future<void> _uploadProfileImage() async {
    if (profileImage.value == null) return;

    isUploading.value = true;

    try {
      final user = _authController.currentUser.value;
      if (user == null) throw Exception('User not found');

      // Upload to Firebase Storage
      String? downloadUrl = await _storageService.uploadProfileImage(
        profileImage.value!,
        user.uid,
      );

      if (downloadUrl != null) {
        // Update Firestore
        await _firestoreService.updateProfileImage(user.uid, downloadUrl);

        // Update local state
        profileImageUrl.value = downloadUrl;
        _authController.currentUser.value = user.copyWith(
          profileImage: downloadUrl,
        );

        debugPrint('[Success] Profile image updated');
      }
    } catch (e) {
      debugPrint('[Error] Failed to upload image: $e');
    } finally {
      isUploading.value = false;
    }
  }

  // ── Update Name ──
  Future<void> updateName(String newName) async {
    if (newName.isEmpty) {
      debugPrint('[Error] Name cannot be empty');
      nameController.text = name.value; // Reset to old name
      return;
    }

    isLoading.value = true;

    try {
      final user = _authController.currentUser.value;
      if (user == null) throw Exception('User not found');

      // Update Firestore
      await _firestoreService.updateUser(user.uid, {'name': newName});

      // Update local state
      name.value = newName;
      _authController.currentUser.value = user.copyWith(name: newName);

      debugPrint('[Success] Name updated successfully');
    } catch (e) {
      debugPrint('[Error] Failed to update name: $e');
      nameController.text = name.value; // Reset to old name
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    nameFocusNode.dispose();
    super.onClose();
  }
}
