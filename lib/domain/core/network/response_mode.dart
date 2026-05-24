import 'dart:io';

class MResponse<T> {
  MResponse({
    this.success = true,
    this.statusCode = HttpStatus.ok,
    this.message = '',
    this.data,
  });
  bool success;
  int statusCode;
  String message;
  dynamic data;

  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'message': message,
      'data': data,
    };
  }

  void error(String e) {
    success = false;
    message = e;
    if (T is List) {
      data = [];
    } else if (T is Map) {
      data = {};
    } else {
      data = null;
    }
  }
}
