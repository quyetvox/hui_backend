import 'dart:io';
import 'package:dart_frog/dart_frog.dart';

Future<Response> onRequest(RequestContext context) async {
  return switch (context.request.method) {
    HttpMethod.post => _logout(context),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _logout(RequestContext context) async {
  return Response.json(
    body: {
      'success': true,
      'message': 'Đăng xuất thành công!',
    },
    headers: {
      // Clear cookie immediately by setting Max-Age=0
      'Set-Cookie': 'access_token=; HttpOnly; Path=/; Max-Age=0; SameSite=Lax; Secure',
    },
  );
}
