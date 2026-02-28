// import 'package:e_learning/Model/UserModel/user_model.dart';
// import 'package:e_learning/Routes/app_routes.dart';
// import 'package:e_learning/core/Service/auth_service.dart';
// import 'package:e_learning/core/Service/firestore_service.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class AuthController extends GetxController {
//   final AuthService _authService = AuthService();
//   final FirestoreService _firestoreService =
//       FirestoreService(); // ✅ ADD THIS LINE

//   // ── Text Controllers ──
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController phoneController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//   final TextEditingController confirmPasswordController =
//       TextEditingController();
//   final TextEditingController forgotEmailController =
//       TextEditingController(); // ✅ ADD THIS

//   // ── Form Keys ──
//   final GlobalKey<FormState> signUpFormKey = GlobalKey<FormState>();
//   final GlobalKey<FormState> signInFormKey =
//       GlobalKey<FormState>(); // ✅ ADD THIS
//   final GlobalKey<FormState> forgotPasswordFormKey =
//       GlobalKey<FormState>(); // ✅ ADD THIS

//   // ── Loading State ──
//   RxBool isLoading = false.obs;

//   // ── Password Visibility ──
//   RxBool isPasswordVisible = false.obs;
//   RxBool isConfirmPasswordVisible = false.obs;

//   void togglePassword() => isPasswordVisible.toggle();
//   void toggleConfirmPassword() => isConfirmPasswordVisible.toggle();

//   Future<void> signUp() async {
//     if (!signUpFormKey.currentState!.validate()) return;

//     if (passwordController.text.trim() !=
//         confirmPasswordController.text.trim()) {
//       Get.snackbar(
//         'Error',
//         'Passwords do not match',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.redAccent,
//         colorText: Colors.white,
//       );
//       return;
//     }

//     isLoading.value = true;

//     try {
//       // ✅ Step 1: Create Firebase Auth account
//       UserCredential? result = await _authService.signUp(
//         emailController.text.trim(),
//         passwordController.text.trim(),
//       );

//       if (result != null && result.user != null) {
//         // ✅ Step 2: Create User Model
//         UserModel newUser = UserModel(
//           uid: result.user!.uid,
//           name: nameController.text.trim(),
//           email: emailController.text.trim(),
//           phone: phoneController.text.trim(),
//           isPremium: false,
//           profileImage: null,
//           createdAt: DateTime.now(),
//         );

//         // ✅ Step 3: Save to Firestore
//         await _firestoreService.createUser(newUser);

//         // ✅ Step 4: Set current user
//         // currentUser.value = newUser;

//         isLoading.value = false;

//         Get.snackbar(
//           'Success 🎉',
//           'Account created successfully!',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.green,
//           colorText: Colors.white,
//         );

//         clearFields();
//         Get.offAllNamed(AppRoutes.bottomAppBarScreen);
//       } else {
//         throw Exception('Failed to create account');
//       }
//     } catch (e) {
//       isLoading.value = false;

//       Get.snackbar(
//         'Error',
//         'Failed to create account: ${e.toString()}',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.redAccent,
//         colorText: Colors.white,
//       );
//     }
//   }

//   // ── Login ──
//   Future<void> login() async {
//     if (!signInFormKey.currentState!.validate()) return; // ✅ Validate form

//     isLoading.value = true;

//     UserCredential? result = await _authService.login(
//       emailController.text.trim(),
//       passwordController.text.trim(),
//     );

//     isLoading.value = false;

//     if (result != null) {
//       Get.snackbar(
//         'Welcome Back 👋',
//         'Logged in successfully!',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.green,
//         colorText: Colors.white,
//       );
//       clearFields();
//       Get.offAllNamed(AppRoutes.bottomAppBarScreen);
//     } else {
//       Get.snackbar(
//         'Error',
//         'Invalid email or password.',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.redAccent,
//         colorText: Colors.white,
//       );
//     }
//   }

//   // ── Clear Fields ── ✅ ADD THIS
//   void clearFields() {
//     nameController.clear();
//     emailController.clear();
//     phoneController.clear();
//     passwordController.clear();
//     confirmPasswordController.clear();
//     isPasswordVisible.value = false;
//     isConfirmPasswordVisible.value = false;
//   }

//   @override
//   void onClose() {
//     nameController.dispose();
//     emailController.dispose();
//     phoneController.dispose();
//     passwordController.dispose();
//     confirmPasswordController.dispose();
//     super.onClose();
//   }

//   /////////
//   ///.  Forget Password
//   Future<void> sendPasswordResetEmail() async {
//     if (!forgotPasswordFormKey.currentState!.validate()) return;

//     isLoading.value = true;

//     try {
//       bool success = await _authService.sendPasswordResetEmail(
//         forgotEmailController.text.trim(),
//       );

//       isLoading.value = false;

//       if (success) {
//         Get.snackbar(
//           'Email Sent 📧',
//           'Password reset link sent to ${forgotEmailController.text.trim()}',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.green,
//           colorText: Colors.white,
//           duration: const Duration(seconds: 4),
//         );

//         forgotEmailController.clear();

//         // Wait 2 seconds then go back to login
//         await Future.delayed(const Duration(seconds: 2));
//         Get.back();
//       } else {
//         Get.snackbar(
//           'Error',
//           'Failed to send reset email. Please check the email address.',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.redAccent,
//           colorText: Colors.white,
//         );
//       }
//     } catch (e) {
//       isLoading.value = false;
//       Get.snackbar(
//         'Error',
//         e.toString(),
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.redAccent,
//         colorText: Colors.white,
//       );
//     }
//   }

// //////.  Logout
// ///

//   // ── Logout ── ✅ ADD THIS
//   Future<void> logout() async {
//     try {
//       // Show loading dialog
//       Get.dialog(
//         const Center(
//           child: CircularProgressIndicator(color: Colors.white),
//         ),
//         barrierDismissible: false,
//       );

//       // Sign out from Firebase
//       await _authService.logout();

//       // Close loading dialog
//       Get.back();

//       // Show success message
//       Get.snackbar(
//         'Logged Out 👋',
//         'You have been logged out successfully',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.green,
//         colorText: Colors.white,
//       );

//       // Navigate to SignIn
//       Get.offAllNamed(AppRoutes.signInPage);
//     } catch (e) {
//       // Close loading dialog
//       Get.back();

//       Get.snackbar(
//         'Error',
//         'Failed to logout: ${e.toString()}',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.redAccent,
//         colorText: Colors.white,
//       );
//     }
//   }

// }
import 'package:e_learning/Model/UserModel/user_model.dart';
import 'package:e_learning/Routes/app_routes.dart';
import 'package:e_learning/core/Service/auth_service.dart';
import 'package:e_learning/core/Service/firestore_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  // ── Text Controllers ──
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  final TextEditingController forgotEmailController = TextEditingController();

  // ── Form Keys ──
  final GlobalKey<FormState> signUpFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> signInFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> forgotPasswordFormKey = GlobalKey<FormState>();

  // ── Loading State ──
  RxBool isLoading = false.obs;

  // ── Password Visibility ──
  RxBool isPasswordVisible = false.obs;
  RxBool isConfirmPasswordVisible = false.obs;

  // ── Current User ── ✅ ADD THIS LINE
  Rx<UserModel?> currentUser = Rx<UserModel?>(null);

  void togglePassword() => isPasswordVisible.toggle();
  void toggleConfirmPassword() => isConfirmPasswordVisible.toggle();

  // ── Load User on Init ── ✅ ADD THIS
  @override
  void onInit() {
    super.onInit();
    _loadCurrentUser();
  }

  // ── Load Current User from Firestore ── ✅ ADD THIS
  Future<void> _loadCurrentUser() async {
    try {
      User? firebaseUser = _authService.currentUser;

      if (firebaseUser != null) {
        UserModel? user = await _firestoreService.getUser(firebaseUser.uid);

        if (user != null && user.isBlocked) {
          await _authService.logout();
          currentUser.value = null;
          print('⚠️ User blocked, signed out');
          return;
        }

        if (user != null) {
          currentUser.value = user;
          print('✅ User loaded: ${user.name}');
        }
      }
    } catch (e) {
      print('❌ Error loading user: $e');
    }
  }

  // ── Refresh User Data ── ✅ ADD THIS
  Future<void> refreshUserData() async {
    await _loadCurrentUser();
  }

  // ── Sign Up ──
  Future<void> signUp() async {
    if (!signUpFormKey.currentState!.validate()) return;

    if (passwordController.text.trim() !=
        confirmPasswordController.text.trim()) {
      Get.snackbar(
        'Error',
        'Passwords do not match',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;

    try {
      UserCredential? result = await _authService.signUp(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      if (result != null && result.user != null) {
        UserModel newUser = UserModel(
          uid: result.user!.uid,
          name: nameController.text.trim(),
          email: emailController.text.trim(),
          phone: phoneController.text.trim(),
          isPremium: false,
          profileImage: null,
          createdAt: DateTime.now(),
        );

        await _firestoreService.createUser(newUser);
        currentUser.value = newUser;

        isLoading.value = false;

        Get.snackbar(
          'Success 🎉',
          'Account created successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        clearFields();

        Get.offAllNamed(AppRoutes.premiumPage);
      } else {
        throw Exception('Failed to create account');
      }
    } catch (e) {
      isLoading.value = false;

      Get.snackbar(
        'Error',
        'Failed to create account: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  // ── Login ──
  Future<void> login() async {
    if (!signInFormKey.currentState!.validate()) return;

    isLoading.value = true;

    try {
      UserCredential? result = await _authService.login(
        emailController.text.trim(),
        passwordController.text.trim(),
      );

      if (result != null && result.user != null) {
        UserModel? user = await _firestoreService.getUser(result.user!.uid);

        if (user != null && user.isBlocked) {
          await _authService.logout();
          currentUser.value = null;
          isLoading.value = false;
          Get.snackbar(
            'Account Blocked',
            'Your account has been blocked. Contact support.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return;
        }

        if (user != null) {
          currentUser.value = user;
        }

        isLoading.value = false;

        Get.snackbar(
          'Welcome Back 👋',
          'Logged in successfully!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );

        clearFields();
        Get.offAllNamed(AppRoutes.bottomAppBarScreen);
      } else {
        throw Exception('Invalid email or password');
      }
    } catch (e) {
      isLoading.value = false;

      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  // ── Forget Password ──
  Future<void> sendPasswordResetEmail() async {
    if (!forgotPasswordFormKey.currentState!.validate()) return;

    isLoading.value = true;

    try {
      bool success = await _authService.sendPasswordResetEmail(
        forgotEmailController.text.trim(),
      );

      isLoading.value = false;

      if (success) {
        Get.snackbar(
          'Email Sent 📧',
          'Password reset link sent to ${forgotEmailController.text.trim()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );

        forgotEmailController.clear();

        await Future.delayed(const Duration(seconds: 2));
        Get.back();
      } else {
        Get.snackbar(
          'Error',
          'Failed to send reset email. Please check the email address.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      isLoading.value = false;
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  // ── Logout ──
  Future<void> logout() async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator(color: Colors.white)),
        barrierDismissible: false,
      );

      await _authService.logout();
      currentUser.value = null;
      clearFields();

      Get.back();

      Get.snackbar(
        'Logged Out 👋',
        'You have been logged out successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.offAllNamed(AppRoutes.signInPage);
    } catch (e) {
      Get.back();

      Get.snackbar(
        'Error',
        'Failed to logout: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  // ── Clear Fields ──
  void clearFields() {
    nameController.clear();
    emailController.clear();
    phoneController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    forgotEmailController.clear();
    isPasswordVisible.value = false;
    isConfirmPasswordVisible.value = false;
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    forgotEmailController.dispose();
    super.onClose();
  }
}
