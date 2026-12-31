import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/api_constants.dart';
import '../../core/services/token_storage_service.dart';

/// حماية المسارات المحمية: يتحقق من وجود توكن صالح قبل فتح أي
/// صفحة محمية، ويحوّل المستخدم إلى شاشة الدخول عند غيابه.
class AuthGuardMiddleware extends GetMiddleware {
  AuthGuardMiddleware({this.priority = 1});

  @override
  final int? priority;

  @override
  RouteSettings? redirect(dynamic route) {
    final tokenStorage = Get.find<TokenStorageService>();
    if (!tokenStorage.isLoggedIn) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}
