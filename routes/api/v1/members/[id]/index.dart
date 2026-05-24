import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_user.dart';
import 'package:hui_backend/domain/tools/extention_helper.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  return switch (context.request.method) {
    HttpMethod.get => _handleGet(context, id),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _handleGet(RequestContext context, String id) async {
  final res = await AppUser.instance.me(id.stringToInt());
  return Response.json(
    statusCode: res.statusCode,
    body: res.toMap(),
  );
}
