import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_hui_cycle.dart';

Future<Response> onRequest(RequestContext context) async {
  return switch (context.request.method) {
    HttpMethod.get => _handleGet(context),
    HttpMethod.post => _handlePost(context),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _handleGet(RequestContext context) async {
  final res = await AppHuiCycle.instance.listCycles();
  return Response.json(
    statusCode: res.success ? HttpStatus.ok : HttpStatus.badRequest,
    body: res.toMap(),
  );
}

Future<Response> _handlePost(RequestContext context) async {
  try {
    final body = await context.request.json() as Map<String, dynamic>;
    final name = body['name']?.toString() ?? '';
    final type = body['type']?.toString() ?? 'month';
    final value = int.tryParse(body['value']?.toString() ?? '0') ?? 0;

    final res = await AppHuiCycle.instance.createCycle(
      name: name,
      type: type,
      value: value,
    );
    return Response.json(
      statusCode: res.success ? HttpStatus.created : HttpStatus.badRequest,
      body: res.toMap(),
    );
  } catch (e) {
    return Response.json(
      statusCode: HttpStatus.badRequest,
      body: {'success': false, 'message': 'Dữ liệu đầu vào không hợp lệ: $e'},
    );
  }
}
