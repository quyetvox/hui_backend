import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_user.dart';
import 'package:hui_backend/domain/core/network/request_model.dart';
import 'package:hui_backend/domain/models/user/user_model.dart';

Future<Response> onRequest(RequestContext context) async {
  return switch (context.request.method) {
    HttpMethod.get => _listMembers(context),
    HttpMethod.post => _createMember(context),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _listMembers(RequestContext context) async {
  final request = MRequest(context);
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

  final res = await AppUser.instance.fetchMembers(payload.userId);
  return Response.json(
    statusCode: res.statusCode,
    body: res.toMap(),
  );
}

Future<Response> _createMember(RequestContext context) async {
  try {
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

    final res = await AppUser.instance.createUser(user.id, body);
    return Response.json(
      statusCode: res.statusCode,
      body: res.toMap(),
    );
  } catch (e) {
    return Response.json(
      statusCode: HttpStatus.internalServerError,
      body: {'success': false, 'message': 'Lỗi máy chủ: $e'},
    );
  }
}
