import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/domain/middlewares/common_middleware.dart';

Handler middleware(Handler handler) {
  return handler
      .use(CommonMiddleware.encryptResponse)
      .use(CommonMiddleware.validateSignature)
      .use(CommonMiddleware.logger)
      .use(_corsMiddleware());
}

Middleware _corsMiddleware() {
  return (handler) {
    return (context) async {
      // Handle preflight OPTIONS requests
      if (context.request.method == HttpMethod.options) {
        return Response(
          headers: _corsHeaders(context),
        );
      }

      final response = await handler(context);
      return response.copyWith(
        headers: {
          ...response.headers,
          ..._corsHeaders(context),
        },
      );
    };
  };
}

Map<String, String> _corsHeaders(RequestContext context) {
  final origin = context.request.headers['origin'] ?? '*';
  return {
    'Access-Control-Allow-Origin': origin,
    'Access-Control-Allow-Headers':
        'Origin, Content-Type, Accept, Authorization, X-Browser-Fingerprint, X-Device-Id, X-Signature, X-Timestamp',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Credentials': 'true',
  };
}
