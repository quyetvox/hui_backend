import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_user.dart';
import 'package:hui_backend/domain/models/auth/jwt_payload.dart';
import 'package:hui_backend/domain/models/user/user_model.dart';

Future<Response> onRequest(RequestContext context) async {
  return switch (context.request.method) {
    HttpMethod.get => _me(context),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _me(RequestContext context) async {
  try {
    final payload = context.read<JWTPayload?>();
    final user = context.read<MUser?>();

    if (payload == null || user == null) {
      return Response.json(
        statusCode: HttpStatus.unauthorized,
        body: {
          'success': false,
          'message': 'Phiên làm việc đã hết hạn hoặc không hợp lệ!',
        },
      );
    }

    // Include the role and account metadata
    final accountData = await AppUser.instance.me(1);

    return Response.json(
      body: accountData.toMap(),
    );
  } catch (e) {
    return Response.json(
      statusCode: HttpStatus.internalServerError,
      body: {
        'success': false,
        'message': 'Lỗi server: $e',
      },
    );
  }
}
