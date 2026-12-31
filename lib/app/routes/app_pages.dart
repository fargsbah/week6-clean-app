import 'package:get/get.dart';

import '../../core/constants/api_constants.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/categories/presentation/pages/categories_page.dart';
import '../bindings/initial_binding.dart';
import '../middlewares/auth_guard_middleware.dart';

/// خريطة مسارات التطبيق مع حماية الصفحات المحمية.
class AppPages {
  AppPages._();

  static String get initialRoute => AppRoutes.categories;

  static final List<GetPage> routes = [
    GetPage(
      name: AppRoutes.login,
      page: () => LoginPage(),
    ),
    GetPage(
      name: AppRoutes.register,
      page: () => RegisterPage(),
    ),
    GetPage(
      name: AppRoutes.categories,
      page: () => const CategoriesPage(),
      binding: CategoriesBinding(),
      middlewares: [AuthGuardMiddleware()],
    ),
  ];
}
