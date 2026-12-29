enum AccountRole { passenger, driver }

extension AccountRoleApi on AccountRole {
  String get apiValue => name;
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.fullName,
    required this.role,
    this.phone,
    this.email,
    this.language = 'fr',
    this.driverVerificationStatus,
  });

  final String id;
  final String fullName;
  final AccountRole role;
  final String? phone;
  final String? email;
  final String language;
  final String? driverVerificationStatus;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final roleValue = json['role'] ?? json['accountType'];
    if (roleValue != 'passenger' && roleValue != 'driver') {
      throw const FormatException('Rôle de compte non pris en charge.');
    }
    return AuthUser(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      role: roleValue == 'passenger'
          ? AccountRole.passenger
          : AccountRole.driver,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      language: json['language'] as String? ?? 'fr',
      driverVerificationStatus: json['driverVerificationStatus'] as String?,
    );
  }
}

class SessionTokens {
  const SessionTokens({required this.accessToken, required this.refreshToken});
  final String accessToken;
  final String refreshToken;

  factory SessionTokens.fromJson(Map<String, dynamic> json) => SessionTokens(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String,
  );
}

class AuthSession {
  const AuthSession({required this.user, required this.tokens});
  final AuthUser user;
  final SessionTokens tokens;

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
    user: AuthUser.fromJson(Map<String, dynamic>.from(json['user'] as Map)),
    tokens: SessionTokens.fromJson(
      Map<String, dynamic>.from(json['tokens'] as Map),
    ),
  );
}

class OtpRequestResult {
  const OtpRequestResult({
    required this.expiresInSeconds,
    required this.resendAfterSeconds,
  });
  final int expiresInSeconds;
  final int resendAfterSeconds;

  factory OtpRequestResult.fromJson(Map<String, dynamic> json) =>
      OtpRequestResult(
        expiresInSeconds: json['expiresInSeconds'] as int,
        resendAfterSeconds: json['resendAfterSeconds'] as int,
      );
}

class RegistrationRequest {
  const RegistrationRequest({
    required this.fullName,
    required this.phone,
    required this.role,
    required this.whatsappOptIn,
  });
  final String fullName;
  final String phone;
  final AccountRole role;
  final bool whatsappOptIn;

  Map<String, dynamic> toJson() => {
    'fullName': fullName.trim(),
    'phone': phone,
    'language': 'fr',
    'accountType': role.apiValue,
    'whatsappOptIn': whatsappOptIn,
  };
}

class OtpChallenge {
  const OtpChallenge({
    required this.phone,
    required this.isRegistration,
    required this.resendAfterSeconds,
    required this.whatsappOptIn,
    this.role,
    this.fullName,
  });
  final String phone;
  final bool isRegistration;
  final int resendAfterSeconds;
  final bool whatsappOptIn;
  final AccountRole? role;
  final String? fullName;
}

class OtpVerificationRequest {
  const OtpVerificationRequest({required this.phone, required this.code});
  final String phone;
  final String code;

  Map<String, dynamic> toJson() => {'phone': phone, 'code': code};
}

class LoginRequest {
  const LoginRequest({required this.phone, required this.whatsappOptIn});
  final String phone;
  final bool whatsappOptIn;

  Map<String, dynamic> toJson() => {
    'phone': phone,
    'whatsappOptIn': whatsappOptIn,
  };
}

class RefreshTokenRequest {
  const RefreshTokenRequest(this.refreshToken);
  final String refreshToken;

  Map<String, dynamic> toJson() => {'refreshToken': refreshToken};
}

class UpdateProfileRequest {
  const UpdateProfileRequest({required this.fullName, required this.language});
  final String fullName;
  final String language;

  Map<String, dynamic> toJson() => {
    'fullName': fullName.trim(),
    'language': language,
  };
}
