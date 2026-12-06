import '../../../core/utils/json_read.dart';
import 'app_user.dart';

/// ردّ `POST /auth/login/` و`POST /auth/register/`: توكنات + صاحبها.
class AuthSession {
  const AuthSession({
    required this.access,
    required this.refresh,
    required this.role,
    required this.user,
  });

  final String access;
  final String refresh;
  final String role;
  final AppUser user;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      access: readString(json['access']),
      refresh: readString(json['refresh']),
      role: readString(json['role']),
      user: AppUser.fromJson(readMap(json['user'])),
    );
  }
}
