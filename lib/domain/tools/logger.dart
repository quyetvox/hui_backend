import 'dart:io';
import 'package:hui_backend/domain/tools/extention_helper.dart';

class Logger {
  Logger._privateConstructor();
  static final Logger instance = Logger._privateConstructor();

  final String _logDir = 'public/logs';

  Future<void> logException(String methodName, Object exception,
      [StackTrace? stackTrace]) async {
    final now = DateTime.now();
    final dateStr = now.dateToString;
    final logFile = File('$_logDir/error_$dateStr.log');

    // Ensure log directory exists
    await Directory(_logDir).create(recursive: true);

    final logEntry = StringBuffer()
      ..writeln('${now.toIso8601String()} - ERROR in $methodName')
      ..writeln('Exception: $exception');
    if (stackTrace != null) {
      logEntry.writeln('StackTrace: $stackTrace');
    }
    await logFile.writeAsString(logEntry.toString(), mode: FileMode.append);
  }

  // log access info
  Future<void> logAccess(String info) async {
    final now = DateTime.now();
    final dateStr = now.dateToString;
    final logFile = File('$_logDir/access_$dateStr.log');

    print(info);

    await Directory(_logDir).create(recursive: true);

    final logEntry = StringBuffer()..writeln(info);
    await logFile.writeAsString(logEntry.toString(), mode: FileMode.append);
  }

  Future<void> logSpam(String info) async {
    final now = DateTime.now();
    final dateStr = now.dateToString;
    final logFile = File('$_logDir/spam_$dateStr.log');

    await Directory(_logDir).create(recursive: true);

    final logEntry = StringBuffer()..writeln(info);
    await logFile.writeAsString(logEntry.toString(), mode: FileMode.append);
  }
}
