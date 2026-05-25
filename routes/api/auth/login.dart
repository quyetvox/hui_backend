import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_auth.dart';
import 'package:hui_backend/domain/core/configs/env.dart';

Future<Response> onRequest(RequestContext context) async {
  return switch (context.request.method) {
    HttpMethod.post => _login(context),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _login(RequestContext context) async {
  try {
    final body = await context.request.json() as Map<String, dynamic>;
    final username = body['user_name'] as String?;
    final password = body['password'] as String?;

    if (username == null || password == null || username.isEmpty || password.isEmpty) {
      return Response.json(
        statusCode: HttpStatus.badRequest,
        body: {
          'success': false,
          'message': 'Số điện thoại và mật khẩu không được bỏ trống!',
        },
      );
    }

    final res = await AppAuth.instance.login(userName: username, password: password);
    
    if (res.success && res.data != null) {
      final dataMap = res.data as Map<String, dynamic>;
      // Extract the access token so we don't return it in the JSON body (security requirement)
      final token = dataMap.remove('access_token')?.toString() ?? '';
      final maxAge = JWT_EXPIRY_DAYS * 24 * 60 * 60;

      return Response.json(
        body: res.toMap(),
        headers: {
          // Set access_token securely as HttpOnly, Lax SameSite cookie
          'Set-Cookie': 'access_token=$token; HttpOnly; Path=/; Max-Age=$maxAge; SameSite=Lax; Secure',
        },
      );
    }

    return Response.json(
      statusCode: HttpStatus.unauthorized,
      body: res.toMap(),
    );
  } catch (e) {
    return Response.json(
      statusCode: HttpStatus.internalServerError,
      body: {
        'success': false,
        'message': 'Đã xảy ra lỗi hệ thống: $e',
      },
    );
  }
}
