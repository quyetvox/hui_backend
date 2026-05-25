import 'dart:io';

import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_bill.dart';
import 'package:hui_backend/domain/core/network/request_model.dart';
import 'package:hui_backend/domain/tools/extention_helper.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  return switch (context.request.method) {
    HttpMethod.get => _handleGet(context, id),
    HttpMethod.post => _handlePost(context, id),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

/// get list bills by member
Future<Response> _handleGet(RequestContext context, String id) async {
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

  final res = await AppBill.instance.fetchUserBills(id.stringToInt());
  return Response.json(
    statusCode: res.statusCode,
    body: res.toMap(),
  );
}

Future<Response> _handlePost(RequestContext context, String id) async {
  return Response(body: 'Thanh toán hoá đơn của thành viên');
}
