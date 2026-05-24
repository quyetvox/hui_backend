import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_auth.dart';

Future<Response> onRequest(RequestContext context) async {
  return switch (context.request.method) {
    HttpMethod.post => _register(context),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _register(RequestContext context) async {
  try {
    final body = await context.request.json() as Map<String, dynamic>;
    final name = body['name'] as String? ?? '';
    final sdt = body['sdt'] as String? ?? '';
    final password = body['password'] as String? ?? '';
    final email = body['email'] as String? ?? '';
    final address = body['address'] as String? ?? '';

    if (name.isEmpty || sdt.isEmpty || password.isEmpty) {
      return Response.json(
        statusCode: HttpStatus.badRequest,
        body: {
          'success': false,
          'message': 'Họ tên, số điện thoại, mật khẩu không được để trống!',
        },
      );
    }

    final res = await AppAuth.instance.register(
      name: name,
      sdt: sdt,
      password: password,
      email: email,
      address: address,
    );

    if (res.success) {
      return Response.json(body: res.toMap());
    }

    return Response.json(
      statusCode: HttpStatus.badRequest,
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
