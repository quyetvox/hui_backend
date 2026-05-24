import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_bill.dart';
import 'package:hui_backend/domain/models/user/user_model.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  return switch (context.request.method) {
    HttpMethod.post => _handlePost(context, id),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _handlePost(RequestContext context, String id) async {
  final body = await context.request.json() as Map<String, dynamic>;

  final user = context.read<MUser?>();
  if (user == null) {
    return Response.json(
      statusCode: HttpStatus.unauthorized,
      body: {
        'success': false,
        'message': 'Phiên làm việc đã hết hạn hoặc không hợp lệ!',
      },
    );
  }

  final res = await AppBill.instance.settleTerm(user.id, id, body);
  if (res.success) {
    return Response.json(body: res.toMap());
  }
  return Response.json(statusCode: HttpStatus.badRequest, body: res.toMap());
}
