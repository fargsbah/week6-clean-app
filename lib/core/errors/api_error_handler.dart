import 'package:dio/dio.dart';

import 'failures.dart';

/// يحوّل استثناءات Dio إلى رسائل [Failure] واضحة بالعربية.
///
/// يُستخدم في طبقة البيانات (DataSources) لالتقاط [DioException]
/// وتحويلها قبل وصولها إلى الـ Repositories وبقية الطبقات.
class ApiErrorHandler {
  ApiErrorHandler._();

  static Failure handle(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const NetworkFailure(
          'انتهت مهلة الاتصال بالخادم، حاول مرة أخرى بعد قليل',
        );

      case DioExceptionType.connectionError:
        return const NetworkFailure(
          'لا يوجد اتصال بالإنترنت، تحقق من الشبكة ثم حاول مرة أخرى',
        );

      case DioExceptionType.badCertificate:
        return const ServerFailure('خطأ في التحقق من شهادة الاتصال الآمن');

      case DioExceptionType.cancel:
        return const NetworkFailure('تم إلغاء الطلب');

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final serverMessage = _extractMessage(error.response?.data);
        switch (statusCode) {
          case 400:
            return ServerFailure(
              serverMessage ?? 'بيانات غير صحيحة، تحقق من الحقول المدخلة',
              statusCode: 400,
            );
          case 401:
            return const AuthFailure(
              'انتهت الجلسة أو بيانات تسجيل الدخول غير صحيحة',
              statusCode: 401,
            );
          case 403:
            return const ServerFailure(
              'ليس لديك صلاحية للوصول إلى هذا المورد',
              statusCode: 403,
            );
          case 404:
            return const ServerFailure(
              'المورد المطلوب غير موجود على الخادم',
              statusCode: 404,
            );
          case 409:
            return const ServerFailure(
              'تعارض: البيانات موجودة مسبقاً',
              statusCode: 409,
            );
          case 500:
            return ServerFailure(
              serverMessage ?? 'حدث خطأ داخلي في الخادم، حاول لاحقاً',
              statusCode: 500,
            );
          default:
            return ServerFailure(
              serverMessage ?? 'حدث خطأ غير متوقع (رمز: $statusCode)',
              statusCode: statusCode,
            );
        }

      case DioExceptionType.unknown:
        return const NetworkFailure(
          'حدث خطأ غير متوقع أثناء الاتصال، حاول مرة أخرى',
        );
    }
  }

  /// يستخرج رسالة مقروءة من جسم رد الـ API.
  ///
  /// يدعم صيغ ASP.NET Core المختلفة:
  /// - `HttpValidationProblemDetails`: خريطة `errors` تحتوي أخطاء الحقول.
  /// - `ProblemDetails`: حقول `detail` / `title`.
  /// - رسائل نصية مباشرة.
  static String? _extractMessage(dynamic data) {
    if (data is Map) {
      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final messages = <String>[];
        errors.forEach((key, value) {
          if (value is List && value.isNotEmpty) {
            messages.add(value.first.toString());
          } else if (value != null) {
            messages.add(value.toString());
          }
        });
        if (messages.isNotEmpty) return messages.join('\n');
      }
      final detail = data['detail'] ?? data['title'] ?? data['message'];
      if (detail is String && detail.trim().isNotEmpty) return detail;
    }
    if (data is String && data.trim().isNotEmpty && data.length < 300) {
      return data.trim();
    }
    return null;
  }
}
