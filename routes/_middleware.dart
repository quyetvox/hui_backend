
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/domain/models/auth/jwt_payload.dart';
import 'package:hui_backend/domain/models/user/user_model.dart';
import 'package:hui_backend/infrastructure/database/db_user.dart';
import 'package:hui_backend/infrastructure/services/jwt_service.dart';

Handler middleware(Handler handler) {
  return handler
      .use(requestLogger())
      .use(_corsMiddleware())
      .use(_sessionMiddleware());
}

Middleware _corsMiddleware() {
  return (handler) {
    return (context) async {
      // Handle preflight OPTIONS requests
      if (context.request.method == HttpMethod.options) {
        return Response(
          headers: _corsHeaders(context),
        );
      }

      final response = await handler(context);
      return response.copyWith(
        headers: {
          ...response.headers,
          ..._corsHeaders(context),
        },
      );
    };
  };
}

Map<String, String> _corsHeaders(RequestContext context) {
  final origin = context.request.headers['origin'] ?? '*';
  return {
    'Access-Control-Allow-Origin': origin,
    'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept, Authorization, x-browser-fingerprint, x-device-id',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Credentials': 'true',
  };
}

Middleware _sessionMiddleware() {
  return (handler) {
    return (context) async {
      final cookiesHeader = context.request.headers['cookie'] ?? '';
      String? token;

      // Extract access_token from cookie: access_token=JWT_VALUE
      if (cookiesHeader.isNotEmpty) {
        final cookies = cookiesHeader.split(';');
        for (final cookie in cookies) {
          final parts = cookie.trim().split('=');
          if (parts.length == 2 && parts[0] == 'access_token') {
            token = parts[1];
            break;
          }
        }
      }

      // If token not found in cookies, try Authorization header
      if (token == null) {
        final authHeader = context.request.headers['authorization'] ?? '';
        if (authHeader.startsWith('Bearer ')) {
          token = authHeader.substring(7);
        }
      }

      JWTPayload? payload;
      MUser? user;

      if (token != null) {
        payload = JWTService.verify(token);
        if (payload != null) {
          if (payload.userId == 9999) {
            user = MUser(
              id: 9999,
              name: 'Chủ Hụi Nguyễn Văn A',
              sdt: '0123456789',
              email: 'admin@huicore.vn',
              address: '123 Đường Hụi, TP. Hồ Chí Minh',
            );
          } else {
            // Fetch user details from database
            final accountData = await DBUser.instance.fetchById(payload.userId);
            if (accountData != null) {
              user = MUser.fromMap(accountData);
            }
          }
        }
      }

      // Provide authentication context down the tree
      final newContext = context
          .provide<JWTPayload?>(() => payload)
          .provide<MUser?>(() => user);

      return handler(newContext);
    };
  };
}
