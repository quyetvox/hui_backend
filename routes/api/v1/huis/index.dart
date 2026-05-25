import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_hui.dart';
import 'package:hui_backend/domain/core/network/request_model.dart';
import 'package:hui_backend/domain/models/user/user_model.dart';

Future<Response> onRequest(RequestContext context) async {
  return switch (context.request.method) {
    HttpMethod.get => _listHuis(context),
    HttpMethod.post => _createHui(context),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _listHuis(RequestContext context) async {
  final payload = MRequest(context).payload;
  if (payload == null) {
    return Response.json(
      statusCode: HttpStatus.unauthorized,
      body: {
        'success': false,
        'message': 'Phiên làm việc đã hết hạn hoặc không hợp lệ!',
      },
    );
  }

  final res = await AppHui.instance.fetch(payload.userId);
  if (res.success) {
    return Response.json(body: res.toMap());
  }
  return Response.json(statusCode: HttpStatus.badRequest, body: res.toMap());
}

Future<Response> _createHui(RequestContext context) async {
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
  final res = await AppHui.instance.createHui(body, user.id);
  if (res.success) {
    return Response.json(body: res.toMap());
  }
  return Response.json(statusCode: HttpStatus.badRequest, body: res.toMap());
}
