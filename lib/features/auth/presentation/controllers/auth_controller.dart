import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/services/token_storage_service.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';

/// Controller المصادقة: تسجيل، دخول، خروج، وفحص حالة الجلسة.
class AuthController extends GetxController {
  AuthController({
    required this.loginUseCase,
    required this.registerUseCase,
    required this.logoutUseCase,
    required this.tokenStorage,
  });

  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final LogoutUseCase logoutUseCase;
  final TokenStorageService tokenStorage;

  final isLoading = false.obs;
  final isLoggedIn = false.obs;
  final userEmail = ''.obs;
  final obscurePassword = true.obs;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _syncSessionState();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void _syncSessionState() {
    isLoggedIn.value = tokenStorage.isLoggedIn;
    userEmail.value = tokenStorage.email ?? '';
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'من فضلك أدخل البريد الإلكتروني';
    }
    final trimmed = value.trim();
    if (!trimmed.contains('@') || !trimmed.contains('.')) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'من فضلك أدخل كلمة المرور';
    }
    if (value.length < 6) {
      return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
    }
    // قواعد كلمة المرور في الخادم (ASP.NET Identity):
    // حرف صغير + حرف كبير + رقم + رمز خاص مثل @
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'كلمة المرور يجب أن تحتوي على حرف صغير (a-z)';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'كلمة المرور يجب أن تحتوي على حرف كبير (A-Z)';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'كلمة المرور يجب أن تحتوي على رقم';
    }
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(value)) {
      return 'كلمة المرور يجب أن تحتوي على رمز خاص مثل @ أو !';
    }
    return null;
  }

  Future<bool> login() async {
    isLoading.value = true;
    try {
      await loginUseCase(
        LoginParams(
          email: emailController.text.trim(),
          password: passwordController.text,
        ),
      );
      _syncSessionState();
      Get.offAllNamed(AppRoutes.categories);
      AppSnackbar.show('تم تسجيل الدخول', 'مرحباً بك مجدداً');
      return true;
    } on Failure catch (failure) {
      AppSnackbar.show('تعذّر تسجيل الدخول', failure.message, isError: true);
      return false;
    } catch (_) {
      AppSnackbar.show('خطأ', 'حدث خطأ غير متوقع، حاول مرة أخرى',
          isError: true);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> register() async {
    isLoading.value = true;
    try {
      await registerUseCase(
        RegisterParams(
          email: emailController.text.trim(),
          password: passwordController.text,
        ),
      );
      AppSnackbar.show('تم إنشاء الحساب',
          'يمكنك الآن تسجيل الدخول بنفس البريد وكلمة المرور');
      Get.offAllNamed(AppRoutes.login);
      return true;
    } on Failure catch (failure) {
      AppSnackbar.show('تعذّر إنشاء الحساب', failure.message, isError: true);
      return false;
    } catch (_) {
      AppSnackbar.show('خطأ', 'حدث خطأ غير متوقع، حاول مرة أخرى',
          isError: true);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await logoutUseCase();
    _syncSessionState();
    emailController.clear();
    passwordController.clear();
    Get.offAllNamed(AppRoutes.login);
  }
}
