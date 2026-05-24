import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_hui_cycle.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  final method = context.request.method;
  final cycleId = int.tryParse(id);

  if (cycleId == null || cycleId <= 0) {
    return Response.json(
      statusCode: HttpStatus.badRequest,
      body: {'success': false, 'message': 'ID chu kỳ không hợp lệ!'},
    );
  }

  switch (method) {
    case HttpMethod.put:
      return _handlePut(context, cycleId);
    case HttpMethod.delete:
      return _handleDelete(context, cycleId);
    default:
      return Response(statusCode: HttpStatus.methodNotAllowed);
  }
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
