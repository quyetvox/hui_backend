import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_hui.dart';
import 'package:hui_backend/domain/core/network/request_model.dart';

Future<Response> onRequest(RequestContext context, String idStr) async {
  final id = int.tryParse(idStr) ?? 0;
  return switch (context.request.method) {
    HttpMethod.put => _updateHui(context, id),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _updateHui(RequestContext context, int id) async {
  final request = MRequest(context);
  final body = await request.body;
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
  final res = await AppHui.instance.updateHui(id, body);
  if (res.success) {
    return Response.json(body: res.toMap());
  }
  return Response.json(statusCode: HttpStatus.badRequest, body: res.toMap());
}
