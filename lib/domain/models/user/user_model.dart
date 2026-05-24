import 'package:hui_backend/domain/tools/extention_helper.dart';

class MUser {
  final int id;
  final String name;
  final String sdt;
  final String email;
  final String address;
  final int role;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  int createdBy;

  Set<String> providedFields;

  MUser({
    required this.id,
    required this.name,
    required this.sdt,
    required this.email,
    required this.address,
    this.createdBy = 0,
    this.role = 3,
    this.createdAt,
    this.updatedAt,
    this.providedFields = const {},
  });

  bool isInvalid() {
    return name.isEmpty;
  }

  factory MUser.fromMap(Map<String, dynamic> map) {
    return MUser(
      id: map['id'].toString().stringToInt(),
      name: map['name']?.toString() ?? '',
      sdt: map['sdt']?.toString() ?? '',
      email: map['email']?.toString() ?? '',
      address: map['address']?.toString() ?? '',
      role: map['role'].toString().stringToInt(defaultValue: 3),
      createdAt: map['created_at']?.toString().stringToDateTime,
      updatedAt: map['updated_at']?.toString().stringToDateTime,
      providedFields: {
        if (map.containsKey('name')) 'name',
        if (map.containsKey('sdt')) 'sdt',
        if (map.containsKey('email')) 'email',
        if (map.containsKey('address')) 'address',
        if (map.containsKey('role')) 'role',
      },
    );
  }

  Map<String, dynamic> toMapResponse() {
    return {
      'id': id,
      'name': name,
      'sdt': sdt,
      'email': email,
      'address': address,
      'role': role,
      //'created_at': createdAt?.toIso8601String(),
      //'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toMapCreate() {
    final map = <String, dynamic>{
      'name': name,
      'sdt': sdt,
      'email': email,
      'address': address,
      'role': role,
      'created_by': createdBy,
    };
    return map;
  }

  Map<String, dynamic> toMapUpdate() {
    final map = <String, dynamic>{};
    if (providedFields.contains('name')) map['name'] = name;
    if (providedFields.contains('sdt')) map['sdt'] = sdt;
    if (providedFields.contains('email')) map['email'] = email;
    if (providedFields.contains('address')) map['address'] = address;
    //if (providedFields.contains('role')) map['role'] = role;
    return map;
  }
}
