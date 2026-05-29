import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_bill.dart';
import 'package:hui_backend/domain/core/network/request_model.dart';

Future<Response> onRequest(RequestContext context) async {
  return switch (context.request.method) {
    //HttpMethod.get => _handleGet(context),
    HttpMethod.post => _handlePost(context),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

// Future<Response> _handleGet(RequestContext context) async {
//   final params = context.request.uri.queryParameters;
//   final memberIdStr = params['member_id'];

//   if (memberIdStr != null) {
//     final memberId = int.tryParse(memberIdStr) ?? 0;
//     final res = await AppBill.instance.fetchUserBills(memberId);
//     if (res.success) {
//       return Response.json(body: res.toMap());
//     }
//   }
//   return Response(statusCode: HttpStatus.notFound);
// }

Future<Response> _handlePost(RequestContext context) async {
  final request = MRequest(context);
  final body = await request.body;
  if (request.payload == null) {
    return Response.json(
      statusCode: HttpStatus.unauthorized,
      body: {
        'success': false,
        'message': 'Phiên làm việc đã hết hạn hoặc không hợp lệ!',
      },
    );
  }

  final res = await AppBill.instance.payBill(body, request.payload!.userId);
  return Response.json(body: res.toMap(), statusCode: res.statusCode);
}
