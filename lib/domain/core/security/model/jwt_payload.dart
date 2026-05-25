import 'dart:convert';
import 'package:hui_backend/domain/tools/extention_helper.dart';

class JWTPayload {
  const JWTPayload({
    required this.userId,
    required this.role,
    required this.expiryDate,
    required this.createdAt,
  });

  /// user id
  final int userId;

  /// role
  final int role;

  /// When it will expire
  final DateTime expiryDate;

  /// When it was created
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'user_id': userId,
      'role': role,
      'expiry_date': expiryDate.millisecondsSinceEpoch,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  String toJson() => json.encode(toMap());

  factory JWTPayload.fromMap(Map<String, dynamic> map) {
    return JWTPayload(
      userId: map['user_id'].toString().stringToInt(),
      role: map['role'].toString().stringToInt(defaultValue: 3),
      expiryDate: map['expiry_date'].toString().stringToTimeStamp.intToDateTime,
      createdAt: map['created_at'].toString().stringToTimeStamp.intToDateTime,
    );
  }

  factory JWTPayload.fromJson(String source) =>
      JWTPayload.fromMap(json.decode(source) as Map<String, dynamic>);

  bool get isValid => userId != 0 && role != 0;

  bool get isSuper => role == 1;
  bool get isAdmin => role == 2;
  bool get isClient => role == 3;

  bool isCurrentUser(int id) {
    return userId == id;
  }

  bool isSuperOrCurrentUser(int id) {
    if (isSuper) return true;
    if (isCurrentUser(id)) return true;
    return false;
  }
}
