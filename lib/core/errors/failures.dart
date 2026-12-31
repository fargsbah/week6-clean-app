/// تمثيل موحّد للأخطاء في طبقة الـ Domain،
/// حتى لا تعتمد الطبقات العليا على تفاصيل Dio أو HTTP.
abstract class Failure {
  final String message;
  final int? statusCode;

  const Failure(this.message, {this.statusCode});

  @override
  String toString() => 'Failure($statusCode): $message';
}

/// خطأ قادم من الخادم (Bad Request, Not Found, Internal Error...)
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.statusCode});
}

/// خطأ متعلق بالشبكة أو انقطاع الاتصال.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message) : super(statusCode: null);
}

/// خطأ مصادقة (401) — جلسة منتهية أو بيانات دخول خاطئة.
class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.statusCode});
}
