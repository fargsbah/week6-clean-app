/// ثوابت الاتصال بالـ API الحي ومسارات التنقل في التطبيق.
class ApiConstants {
  ApiConstants._();

  /// رابط الـ API الأساسي (الذي استُضيف في الأسبوع الخامس).
  ///
  /// يمكن تجاوزه عند بناء نسخة ويب للتجربة عبر:
  /// `--dart-define=API_BASE_URL=https://...`
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://testapi13.runasp.net',
  );

  // نقاط نهاية المصادقة (ASP.NET Core Identity)
  static const String registerEndpoint = '/register';
  static const String loginEndpoint = '/login';
  static const String refreshEndpoint = '/refresh';

  // نقاط نهاية الأقسام
  static const String categoriesEndpoint = '/api/Categories';
  static String categoryByIdEndpoint(int id) => '/api/Categories/$id';
}

/// أسماء مسارات التطبيق (GetX Named Routes).
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String categories = '/categories';
}
