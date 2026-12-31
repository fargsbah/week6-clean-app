import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// عرض Snackbar آمن: يتخطى العرض في وضع الاختبارات
/// (حيث لا توجد واجهة فعلية) حتى لا تعلق الأنيميشن،
/// ويحمي من أي استثناء أثناء التنقل.
class AppSnackbar {
  AppSnackbar._();

  static void show(
    String title,
    String message, {
    bool isError = false,
  }) {
    if (kDebugMode && Get.testMode) return;
    try {
      if (Get.context == null) return;
      Get.snackbar(
        title,
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: isError ? const Color(0xFFB3261E) : null,
        colorText: isError ? const Color(0xFFFFFFFF) : null,
      );
    } catch (_) {
      // تجاهل أخطاء العرض — لا يجب أن توقف منطق العمل.
    }
  }
}
