// ignore_for_file: type_annotate_public_apis, avoid_print

class StackTrack {
  static const bool _isDebug = false;
  static const bool _isErrorLogs = true;

  static void debugging(dynamic data) {
    if (_isDebug) print(data);
  }

  static void printError(dynamic data) {
    if (_isErrorLogs) print(data);
  }

  static void logs(String e) {
    final frames = StackTrace.current.toString().split('\n');
    final frame = frames.elementAtOrNull(1);
    if (frame != null) {
      final list = frames.elementAtOrNull(1)!.split(' ')
        ..removeWhere((e) => e.isEmpty);
      print('Location: ${list[2]}, Method: ${list[1]}, Error: $e');
      return;
    }
    print('Unknown Error!');
  }
}
