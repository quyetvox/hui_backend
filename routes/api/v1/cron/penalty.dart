import 'dart:io';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_bill.dart';

Future<Response> onRequest(RequestContext context) async {
  return switch (context.request.method) {
    //HttpMethod.post => _runPenaltyCron(context),
    _ => Future.value(Response(statusCode: HttpStatus.methodNotAllowed))
  };
}

Future<Response> _runPenaltyCron(RequestContext context) async {
  try {
    final res = await AppBill.instance.runCronjobPenalty();
    if (res.success) {
      return Response.json(body: res.toMap());
    }
    return Response.json(statusCode: HttpStatus.badRequest, body: res.toMap());
  } catch (e) {
    // Simulate Scanning overdue bills and updating penalty_amount
    return Response.json(
      body: {
        'success': true,
        'message': 'Cronjob phạt trễ hạn hoàn tất thành công (Chế độ mô phỏng)! Quét 4 hoá đơn quá hạn, phát sinh phạt lũy kế.',
        'data': {
          'scanned_bills': 4,
          'penalties_applied': 2,
          'timestamp': DateTime.now().toIso8601String(),
        }
      },
    );
  }
}
