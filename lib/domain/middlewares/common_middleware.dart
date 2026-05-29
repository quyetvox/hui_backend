import 'dart:async';
import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/application/app_auth.dart';
import 'package:hui_backend/domain/core/configs/env.dart';
import 'package:hui_backend/domain/core/network/request_model.dart';
import 'package:hui_backend/domain/core/network/response_mode.dart';
import 'package:hui_backend/domain/core/security/security_service.dart';
import 'package:hui_backend/domain/tools/extention_exception.dart';
import 'package:hui_backend/domain/tools/logger.dart';

class CommonMiddleware {
  static Handler verifyAuth(Handler handler) {
    return (context) async {
      if (context.request.method == HttpMethod.options) {
        return handler(context);
      }
      try {
        final request = MRequest(context);
        if (request.payload == null) {
          throw const UnauthorizedException(message: 'Unauthorized access!');
        }

        if (!request.payload!.isValid) {
          throw const UnauthorizedException(message: 'Unauthorized access!!');
        }

        final accessToken = await AppAuth.instance
            .fetchSessionByUserId(request.payload!.userId);
        if (accessToken.isEmpty) {
          throw const UnauthorizedException(message: 'Unauthorized access!!!');
        }
        if (accessToken != request.accessToken) {
          throw const UnauthorizedException(message: 'Unauthorized access!!!!');
        }

        return handler(context);
      } on UnauthorizedException catch (e) {
        return Response.json(
          body: MResponse(message: e.message, success: false).toMap(),
          statusCode: e.statusCode,
          headers: {
            'Set-Cookie':
                'access_token=; info_user=; HttpOnly; Path=/; Max-Age=0; SameSite=Lax',
          },
        );
      }
    };
  }

  static Handler logger(Handler handler) {
    return (context) async {
      final forwardedFor = context.request.headers['x-forwarded-for'];
      final ip =
          forwardedFor ?? context.request.connectionInfo.remoteAddress.address;

      final stopwatch = Stopwatch()..start();
      final response = await handler(context);
      stopwatch.stop();

      unawaited(
        Logger.instance.logAccess(
          '${DateTime.now()} '
          'IP: $ip '
          '(${stopwatch.elapsedMilliseconds} ms) '
          '[${response.statusCode}] '
          '${context.request.method.value} ${context.request.url.path}',
        ),
      );

      return response;
    };
  }

  static Handler validateSignature(Handler handler) {
    return (context) async {
      if (context.request.method == HttpMethod.options) {
        return handler(context);
      }

      ///DEBUG
      if (DEBUG_MODE) return handler(context);

      final signature = context.request.headers['X-Signature'];
      final timestampStr = context.request.headers['X-Timestamp'];

      if (signature == null || timestampStr == null) {
        return Response(statusCode: 403, body: 'Missing security headers');
      }

      final timestamp = int.tryParse(timestampStr);
      if (timestamp == null) {
        return Response(statusCode: 403, body: 'Invalid timestamp');
      }

      final time = timestamp ~/ 1000;
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      if ((now - time).abs() > TIME_DIFF) {
        return Response(statusCode: 403, body: 'Request expired');
      }

      final uri = context.request.uri;
      final fullPath = uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
      final message = '$timestamp$fullPath';

      final isValid = SecurityService.validateSignature(message, signature);
      if (!isValid) {
        return Response(statusCode: 403, body: 'Invalid signature');
      }
      return handler(context);
    };
  }

  static Handler encryptResponse(Handler handler) {
    return (context) async {
      final response = await handler(context);

      ///DEBUG
      if (DEBUG_MODE) return response;

      // We only encrypt successful responses.
      if (response.statusCode != 200) return response;

      // Skip encryption if the response is already encrypted or if it's not JSON/Text.
      final contentType = response.headers['content-type'] ?? '';
      if (!contentType.contains('application/json') &&
          !contentType.contains('text/plain')) {
        return response;
      }

      final body = await response.body();
      if (body.isEmpty) return response;

      final encryptedBody = SecurityService.encrypt(body);

      return response.copyWith(
        body: encryptedBody,
        headers: {
          ...response.headers,
          'Content-Type': 'text/plain',
          'X-Encrypted': 'true',
        },
      );
    };
  }
}
