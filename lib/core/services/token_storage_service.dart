import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// خدمة حفظ توكنات المصادقة محلياً باستخدام GetStorage.
///
/// تُسجَّل كـ [GetxService] في الـ Dependency Injection،
/// وتُستخدم من الـ AuthInterceptor ومن الـ AuthGuardMiddleware
/// ومن الـ Controllers.
class TokenStorageService extends GetxService {
  TokenStorageService() : _box = GetStorage(boxName);

  static const String boxName = 'auth_box';

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _expiresAtKey = 'expires_at';
  static const String _emailKey = 'user_email';

  final GetStorage _box;

  String? get accessToken => _box.read<String>(_accessTokenKey);

  String? get refreshToken => _box.read<String>(_refreshTokenKey);

  String? get email => _box.read<String>(_emailKey);

  /// تاريخ انتهاء التوكن الحالي (وقت Unix بالمللي ثانية).
  DateTime? get expiresAt {
    final millis = _box.read<int>(_expiresAtKey);
    if (millis == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(millis);
  }

  bool get hasToken => accessToken != null && accessToken!.isNotEmpty;

  bool get isTokenExpired {
    final expiry = expiresAt;
    if (expiry == null) return true;
    return DateTime.now().isAfter(expiry);
  }

  /// المستخدم مسجّل دخوله إذا كان هناك توكن ولم ينتهِ بعد.
  bool get isLoggedIn => hasToken && !isTokenExpired;

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    required int expiresInSeconds,
    String? email,
  }) async {
    final expiry = DateTime.now().add(Duration(seconds: expiresInSeconds));
    await _box.write(_accessTokenKey, accessToken);
    await _box.write(_refreshTokenKey, refreshToken);
    await _box.write(_expiresAtKey, expiry.millisecondsSinceEpoch);
    if (email != null) {
      await _box.write(_emailKey, email);
    }
  }

  Future<void> updateAccessToken(
    String newAccessToken, {
    String? newRefreshToken,
    int? expiresInSeconds,
  }) async {
    await _box.write(_accessTokenKey, newAccessToken);
    if (newRefreshToken != null) {
      await _box.write(_refreshTokenKey, newRefreshToken);
    }
    if (expiresInSeconds != null) {
      final expiry = DateTime.now().add(Duration(seconds: expiresInSeconds));
      await _box.write(_expiresAtKey, expiry.millisecondsSinceEpoch);
    }
  }

  /// مسح كل بيانات الجلسة (تسجيل الخروج).
  Future<void> clear() async {
    await _box.erase();
  }
}
