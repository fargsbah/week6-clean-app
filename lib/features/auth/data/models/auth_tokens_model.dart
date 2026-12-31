import '../../domain/entities/auth_tokens.dart';

/// نموذج البيانات لرد تسجيل الدخول / تجديد التوكن.
/// الـ API يرجع: { tokenType, accessToken, expiresIn, refreshToken }
class AuthTokensModel extends AuthTokens {
  const AuthTokensModel({
    required super.accessToken,
    required super.refreshToken,
    required super.expiresIn,
    super.tokenType,
  });

  factory AuthTokensModel.fromJson(Map<String, dynamic> json) {
    return AuthTokensModel(
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      expiresIn: (json['expiresIn'] as num?)?.toInt() ?? 3600,
      tokenType: json['tokenType'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'tokenType': tokenType,
        'accessToken': accessToken,
        'expiresIn': expiresIn,
        'refreshToken': refreshToken,
      };
}
