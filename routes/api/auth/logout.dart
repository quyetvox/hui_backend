import 'dart:async';
import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_auth.dart';
import 'package:hui_backend/domain/core/network/request_model.dart';

Future<Response> onRequest(RequestContext context) async {
  return switch (context.request.method) {
    HttpMethod.post => _logout(context),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _logout(RequestContext context) async {
  final request = MRequest(context);
  final userId = request.payload?.userId ?? 0;
  if (userId != 0) {
    unawaited(AppAuth.instance.deleteAccessToken(userId));
  }
  return Response.json(
    body: {
      'success': true,
      'message': 'Đăng xuất thành công!',
    },
    headers: {
      // Clear cookie immediately by setting Max-Age=0
      'Set-Cookie':
          'access_token=; HttpOnly; Path=/; Max-Age=0; SameSite=Lax; Secure',
    },
  );
}
