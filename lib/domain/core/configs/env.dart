import 'dart:io';

final DB_HOST = Platform.environment['DB_HOST'] ?? '';
final DB_PORT = int.tryParse(Platform.environment['DB_PORT'] ?? '3306') ?? 3306;
final DB_NAME = Platform.environment['DB_NAME'] ?? '';
final DB_USERNAME = Platform.environment['DB_USERNAME'] ?? '';
final DB_PASSWORD = Platform.environment['DB_PASSWORD'] ?? '';
final PUBLIC_PATH = Platform.environment['PUBLIC_PATH'] ?? 'public/static/';
final JWT_SECRET = Platform.environment['JWT_SECRET'] ?? '';
final JWT_EXPIRY_DAYS =
    int.tryParse(Platform.environment['JWT_EXPIRY_DAYS'] ?? '7') ?? 7;
final DEFAULT_PASSWORD = Platform.environment['DEFAULT_PASSWORD'] ?? '';
final UTC = Platform.environment['UTC'] ?? '7';
final DOMAIN_NAME = Platform.environment['DOMAIN_NAME'] ?? '';
final FRONTEND_URL = 'http://$DOMAIN_NAME:5000';
final APP_NAME = Platform.environment['APP_NAME'] ?? '';
final API_SECRET_KEY = Platform.environment['API_SECRET_KEY'] ?? '';
final TIME_DIFF =
    int.tryParse(Platform.environment['TIME_DIFF'] ?? '300') ?? 600;
const DEBUG_MODE = bool.fromEnvironment('DEBUG_MODE', defaultValue: false);
