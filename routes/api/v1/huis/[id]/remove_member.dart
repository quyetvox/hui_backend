import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_hui.dart';

Future<Response> onRequest(RequestContext context, String idStr) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }

  try {
    final id = int.tryParse(idStr) ?? 0;
    final body = await context.request.json() as Map<String, dynamic>;
    final userId = int.tryParse(body['user_id']?.toString() ?? '') ?? 0;

    if (userId <= 0) {
      return Response.json(
        statusCode: HttpStatus.badRequest,
        body: {'success': false, 'message': 'Mã thành viên không hợp lệ!'},
      );
    }

    try {
      final res = await AppHui.instance.removeMemberFromHui(id, userId);
      if (res.success) {
        return Response.json(body: res.toMap());
      }
      return Response.json(
          statusCode: HttpStatus.badRequest, body: res.toMap());
    } catch (e) {
      // Mock fallback
      return Response.json(
        body: {
          'success': false,
          'message': 'Xoá thành viên vào dây hụi thất bại (Chế độ mô phỏng)!',
        },
      );
    }
  } catch (e) {
    return Response.json(
      statusCode: HttpStatus.internalServerError,
      body: {'success': false, 'message': 'Lỗi máy chủ: $e'},
    );
  }
}
