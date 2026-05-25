import 'package:dart_frog/dart_frog.dart';
import 'package:hui_backend/domain/middlewares/common_middleware.dart';

Handler middleware(Handler handler) => CommonMiddleware.verifyAuth(handler);
