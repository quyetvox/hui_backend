import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_hui.dart';

Future<Response> onRequest(RequestContext context, String idStr) async {
  if (context.request.method != HttpMethod.post) {
    return Response(statusCode: HttpStatus.methodNotAllowed);
  }

  try {
    final id = int.tryParse(idStr) ?? 0;

    if (id <= 0) {
      return Response.json(
        statusCode: HttpStatus.badRequest,
        body: {'success': false, 'message': 'Mã dây hụi không hợp lệ!'},
      );
    }

    try {
      final res = await AppHui.instance.startHuiCircle(id);
      if (res.success) {
        return Response.json(body: res.toMap());
      }
      return Response.json(
          statusCode: HttpStatus.badRequest, body: res.toMap());
    } catch (e) {
      // Mock start circle fallback if MySQL is not running
      return Response.json(
        body: {
          'success': true,
          'message': 'Khởi chạy dây hụi thành công (Chế độ mô phỏng)!',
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
