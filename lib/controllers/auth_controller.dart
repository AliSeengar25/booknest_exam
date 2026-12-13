import 'package:booknest_exam/constants/app_api.dart';
import 'package:booknest_exam/constants/app_routes.dart';
import 'package:booknest_exam/controllers/api_controller.dart';
import 'package:booknest_exam/controllers/books_controller.dart';
import 'package:booknest_exam/controllers/main_controller.dart';
import 'package:booknest_exam/models/user_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  final ApiController _apiController = Get.find<ApiController>();

  final RxBool isObscured = true.obs;
  final RxBool isRegisterPasswordObscured = true.obs;
  final RxBool isConfirmPasswordObscured = true.obs;
  final RxBool rememberMe = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingProfile = false.obs;
  final RxnString profileErrorMessage = RxnString();
  final Rxn<UserModel> currentUser = Rxn<UserModel>();

  void toggleObscurity() {
    isObscured.value = !isObscured.value;
  }

  void toggleRegisterPassword() {
    isRegisterPasswordObscured.value = !isRegisterPasswordObscured.value;
  }

  void toggleConfirmPassword() {
    isConfirmPasswordObscured.value = !isConfirmPasswordObscured.value;
  }

  void toggleRememberMe() {
    rememberMe.value = !rememberMe.value;
  }

  Future<bool> restoreSession() async {
    try {
      if (!await _apiController.hasToken()) {
        currentUser.value = null;
        return false;
      }

      final response = await _apiController.get(
        url: ApiEndpoints.me,
        isSecured: true,
      );

      if (response.isSuccess) {
        final userData = response.result?['user'];

        if (userData is Map) {
          currentUser.value = UserModel.fromJson(
            Map<String, dynamic>.from(userData),
          );

          return true;
        }
      }

      if (response.statusCode == 401) {
        await _apiController.clearToken();
      }

      currentUser.value = null;
      return false;
    } catch (_) {
      currentUser.value = null;
      return false;
    }
  }

  Future<void> login({required String email, required String password}) async {
    final cleanEmail = email.trim();

    if (cleanEmail.isEmpty || password.isEmpty) {
      _showMessage('Missing details', 'Enter your email and password.');
      return;
    }

    if (isLoading.value) return;
    isLoading.value = true;

    try {
      final response = await _apiController.post(
        url: ApiEndpoints.login,
        body: {'email': cleanEmail, 'password': password},
      );

      if (!response.isSuccess) {
        _showMessage(
          'Login failed',
          response.message ?? _loginErrorMessage(response.statusCode),
        );
        return;
      }

      final payload = response.result;
      final accessToken = payload?['accessToken']?.toString();
      final userData = payload?['user'];

      if (accessToken == null || accessToken.isEmpty || userData is! Map) {
        _showMessage(
          'Login failed',
          'The server response did not contain the expected access token and user.',
        );
        return;
      }

      await _apiController.saveToken(accessToken, rememberMe: rememberMe.value);

      currentUser.value = UserModel.fromJson(
        Map<String, dynamic>.from(userData),
      );

      Get.offAllNamed(AppRoutes.main);
    } catch (_) {
      _showMessage('Login failed', 'Something went wrong. Please try again.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();

    if (cleanName.isEmpty || cleanEmail.isEmpty || password.isEmpty) {
      _showMessage(
        'Missing details',
        'Complete all fields to create an account.',
      );
      return false;
    }

    if (cleanName.length > 120) {
      _showMessage('Invalid name', 'Name must be 120 characters or fewer.');
      return false;
    }

    if (password.length < 6) {
      _showMessage(
        'Invalid password',
        'Password must contain at least 6 characters.',
      );
      return false;
    }

    if (isLoading.value) return false;
    isLoading.value = true;

    try {
      final response = await _apiController.post(
        url: ApiEndpoints.register,
        body: {'name': cleanName, 'email': cleanEmail, 'password': password},
      );

      if (!response.isSuccess) {
        _showMessage(
          'Sign up failed',
          response.message ??
              'Unable to create your account. Please try again.',
        );
        return false;
      }

      _showMessage(
        'Account created',
        response.message ?? 'Account created. Please log in.',
      );
      return true;
    } catch (_) {
      _showMessage('Sign up failed', 'Something went wrong. Please try again.');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCurrentUser() async {
    if (isLoadingProfile.value) return;
    isLoadingProfile.value = true;
    profileErrorMessage.value = null;

    try {
      final response = await _apiController.get(
        url: ApiEndpoints.me,
        isSecured: true,
      );

      if (!response.isSuccess) {
        if (response.statusCode == 401) {
          await logout();
          return;
        }
        profileErrorMessage.value =
            response.message ?? 'Unable to load your profile.';
        return;
      }

      final userData = response.result?['user'];
      if (userData is Map) {
        currentUser.value = UserModel.fromJson(
          Map<String, dynamic>.from(userData),
        );
        profileErrorMessage.value = null;
      } else {
        profileErrorMessage.value =
            'The server returned an unexpected profile format.';
      }
    } catch (_) {
      profileErrorMessage.value =
          'Something went wrong while loading your profile.';
    } finally {
      isLoadingProfile.value = false;
    }
  }

  Future<void> logout() async {
    await _apiController.clearToken();
    currentUser.value = null;
    profileErrorMessage.value = null;
    if (Get.isRegistered<BooksController>()) {
      Get.delete<BooksController>(force: true);
    }
    if (Get.isRegistered<MainController>()) {
      Get.delete<MainController>(force: true);
    }
    Get.offAllNamed(AppRoutes.login);
  }

  String _loginErrorMessage(int? statusCode) {
    if (statusCode == 401) return 'Invalid email or password.';
    if (statusCode == 422) return 'Please check the details you entered.';
    return 'Unable to log in. Please try again.';
  }

  void _showMessage(String title, String message) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      margin: EdgeInsets.all(16),
    );
  }
}
