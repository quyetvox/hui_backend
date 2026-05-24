import 'package:hui_backend/domain/tools/extention_helper.dart';

class MAccount {
  final int id;
  final int? userId;
  final String role; // 'super admin', 'admin', 'client'
  final String? passwordHash;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  MAccount({
    required this.id,
    this.userId,
    required this.role,
    this.passwordHash,
    this.createdAt,
    this.updatedAt,
  });

  factory MAccount.fromMap(Map<String, dynamic> map) {
    return MAccount(
      id: int.tryParse(map['id']?.toString() ?? '0') ?? 0,
      userId: int.tryParse(map['user_id']?.toString() ?? ''),
      role: map['role']?.toString() ?? 'client',
      passwordHash: map['password_hash']?.toString(),
      createdAt: map['created_at']?.toString().stringToDateTime,
      updatedAt: map['updated_at']?.toString().stringToDateTime,
    );
  }

  Map<String, dynamic> toMapResponse() {
    return {
      'id': id,
      'user_id': userId,
      'role': role,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toMapCreate() {
    final map = <String, dynamic>{
      'role': role,
      'password_hash': passwordHash,
    };
    if (id > 0) {
      map['id'] = id;
    }
    if (userId != null) {
      map['user_id'] = userId;
    }
    return map;
  }
}
