import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_user.dart';
import 'package:hui_backend/domain/core/network/request_model.dart';

Future<Response> onRequest(RequestContext context) async {
  return switch (context.request.method) {
    HttpMethod.get => _me(context),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _me(RequestContext context) async {
  try {
    final request = MRequest(context);
    final payload = request.payload;

    if (payload == null) {
      return Response.json(
        statusCode: HttpStatus.unauthorized,
        body: {
          'success': false,
          'message': 'Phiên làm việc đã hết hạn hoặc không hợp lệ!',
        },
      );
    }

    // Include the role and account metadata
    final accountData = await AppUser.instance.me(payload.userId);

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
