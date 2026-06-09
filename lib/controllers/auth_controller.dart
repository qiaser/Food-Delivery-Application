import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../data/models/user_model.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../utils/app_helpers.dart';

class AuthController extends GetxController {
  final AuthService _authService = Get.find<AuthService>();

  final RxBool isLoading = false.obs;
  final RxBool isPasswordVisible = false.obs;
  final RxBool isConfirmPasswordVisible = false.obs;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final nameController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final loginFormKey = GlobalKey<FormState>();
  final registerFormKey = GlobalKey<FormState>();

  UserModel? get currentUser => _authService.currentUser.value;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    nameController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    isPasswordVisible.toggle();
  }

  void toggleConfirmPasswordVisibility() {
    isConfirmPasswordVisible.toggle();
  }

  Future<void> loginWithGoogle() async {
    isLoading.value = true;
    try {
      final success = await _authService.loginWithGoogle();
      if (success) {
        AppHelpers.showSnackbar(
          title: 'Welcome back!',
          message: 'Signed in with Google successfully',
          type: SnackbarType.success,
        );
        Get.offAllNamed(AppRoutes.home);
      }
    } catch (e) {
      AppHelpers.showSnackbar(
        title: 'Sign In Failed',
        message: e.toString(),
        type: SnackbarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithEmail() async {
    if (!loginFormKey.currentState!.validate()) return;
    isLoading.value = true;
    try {
      final success = await _authService.loginWithEmail(
        emailController.text.trim(),
        passwordController.text,
      );
      if (success) {
        Get.offAllNamed(AppRoutes.home);
      } else {
        AppHelpers.showSnackbar(
          title: 'Login Failed',
          message: 'Invalid email or password',
          type: SnackbarType.error,
        );
      }
    } catch (e) {
      AppHelpers.showSnackbar(
        title: 'Error',
        message: e.toString(),
        type: SnackbarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register() async {
    if (!registerFormKey.currentState!.validate()) return;
    if (passwordController.text != confirmPasswordController.text) {
      AppHelpers.showSnackbar(
        title: 'Error',
        message: 'Passwords do not match',
        type: SnackbarType.error,
      );
      return;
    }
    isLoading.value = true;
    try {
      final success = await _authService.register(
        nameController.text.trim(),
        emailController.text.trim(),
        passwordController.text,
      );
      if (success) {
        Get.offAllNamed(AppRoutes.home);
      }
    } catch (e) {
      AppHelpers.showSnackbar(
        title: 'Registration Failed',
        message: e.toString(),
        type: SnackbarType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    Get.offAllNamed(AppRoutes.login);
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    if (!GetUtils.isEmail(value)) return 'Enter a valid email';
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  String? validateName(String? value) {
    if (value == null || value.isEmpty) return 'Name is required';
    if (value.length < 2) return 'Name must be at least 2 characters';
    return null;
  }
}
