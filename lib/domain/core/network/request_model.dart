import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/domain/core/security/jwt_service.dart';
import 'package:hui_backend/domain/core/security/model/jwt_payload.dart';

class MRequest {
  final RequestContext context;
  MRequest(this.context);

  String get accessToken {
    final authHeader = context.request.headers['Authorization'];
    if (authHeader != null && authHeader.contains('Bearer')) {
      return authHeader.replaceAll('Bearer', '').trim();
    }

    final cookieHeader = context.request.headers['Cookie'];
    if (cookieHeader != null) {
      final cookies = cookieHeader.split(';');
      for (final cookie in cookies) {
        final parts = cookie.trim().split('=');
        if (parts.length == 2 && parts[0] == 'access_token') {
          return parts[1];
        }
      }
    }

    return '';
  }

  String get date => context.request.headers['X-Client-Date'] ?? '';
  Map<String, dynamic> get headers => context.request.headers;
  JWTPayload? get payload => JWTService.verify(accessToken);

  Future<Map<String, dynamic>> get body async {
    if (context.request.method == HttpMethod.post ||
        context.request.method == HttpMethod.put) {
      final json = await context.request.json();
      if (json is Map<String, dynamic>) {
        return json;
      }
    }
    return <String, dynamic>{};
  }

  Future<FormData?> get formData async {
    try {
      return context.request.formData();
    } catch (e) {
      return null;
    }
  }

  Map<String, dynamic> get queryParameters =>
      context.request.uri.queryParameters.isNotEmpty
          ? context.request.uri.queryParameters
          : <String, dynamic>{};

  String get clientIP {
    final headers = context.request.headers;
    return (headers['x-forwarded-for']?.split(',').first ??
            headers['x-real-ip'] ??
            context.request.connectionInfo.remoteAddress.address)
        .split(':')
        .last;
  }
}
