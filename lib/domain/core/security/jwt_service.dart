import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:hui_backend/domain/core/configs/env.dart';
import 'package:hui_backend/domain/core/security/model/jwt_payload.dart';

class JWTService {
  /// Sign a payload
  static String sign(int userId, int role) {
    final payload = JWTPayload(
      userId: userId,
      role: role,
      expiryDate: DateTime.now().add(Duration(days: JWT_EXPIRY_DAYS)),
      createdAt: DateTime.now(),
    );
    final secret = JWT_SECRET;
    final jwt = JWT(payload.toMap());
    return jwt.sign(SecretKey(secret));
  }

  /// Verify a token
  static JWTPayload? verify(String token) {
    try {
      final secret = JWT_SECRET;
      final jwt = JWT.verify(token, SecretKey(secret));
      final payload = JWTPayload.fromMap(jwt.payload as Map<String, dynamic>);
      if (payload.expiryDate.isAfter(DateTime.now())) {
        return payload;
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
