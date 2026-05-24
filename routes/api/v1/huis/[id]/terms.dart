import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_term.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  return switch (context.request.method) {
    HttpMethod.get => _handleGet(context, id),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _handleGet(RequestContext context, String id) async {
  final res = await AppTerm.instance.listTermsByHuiId(int.tryParse(id) ?? 0);
  return Response.json(
    statusCode: res.statusCode,
    body: res.toMap(),
  );
}
