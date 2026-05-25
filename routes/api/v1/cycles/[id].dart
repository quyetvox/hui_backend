import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_hui_cycle.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  return switch (context.request.method) {
    HttpMethod.put => _handlePut(context, int.parse(id)),
    HttpMethod.delete => _handleDelete(context, int.parse(id)),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _handlePut(RequestContext context, int id) async {
  try {
    final body = await context.request.json() as Map<String, dynamic>;
    final name = body['name']?.toString();
    final type = body['type']?.toString();
    final valueStr = body['value']?.toString();
    final value = valueStr != null ? int.tryParse(valueStr) : null;

    final res = await AppHuiCycle.instance.updateCycle(
      id: id,
      name: name,
      type: type,
      value: value,
    );
    return Response.json(
      statusCode: res.success ? HttpStatus.ok : HttpStatus.badRequest,
      body: res.toMap(),
    );
  } catch (e) {
    return Response.json(
      statusCode: HttpStatus.badRequest,
      body: {'success': false, 'message': 'Dữ liệu đầu vào không hợp lệ: $e'},
    );
  }
}

Future<Response> _handleDelete(RequestContext context, int id) async {
  final res = await AppHuiCycle.instance.deleteCycle(id);
  return Response.json(
    statusCode: res.success ? HttpStatus.ok : HttpStatus.badRequest,
    body: res.toMap(),
  );
}
