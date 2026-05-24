import 'package:hui_backend/domain/tools/extention_helper.dart';

class MHuiUser {
  final int id;
  final int huiId;
  final int userId;
  final int isWithdrawn;
  final int? huiTermId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Set<String> providedFields;

  MHuiUser({
    required this.id,
    required this.huiId,
    required this.userId,
    required this.isWithdrawn,
    this.huiTermId,
    this.createdAt,
    this.updatedAt,
    this.providedFields = const {},
  });

  factory MHuiUser.fromMap(Map<String, dynamic> map) {
    return MHuiUser(
      id: map['id'].toString().stringToInt(),
      huiId: map['hui_id'].toString().stringToInt(),
      userId: map['user_id'].toString().stringToInt(),
      isWithdrawn: map['is_withdrawn'].toString().stringToInt(),
      huiTermId: map['hui_term_id'].toString().stringToInt(),
      createdAt: map['created_at']?.toString().stringToDateTime,
      updatedAt: map['updated_at']?.toString().stringToDateTime,
      providedFields: {
        if (map.containsKey('is_withdrawn')) 'is_withdrawn',
        if (map.containsKey('hui_term_id')) 'hui_term_id',
      },
    );
  }

  Map<String, dynamic> toMapResponse() {
    return {
      'id': id,
      'hui_id': huiId,
      'user_id': userId,
      'is_withdrawn': isWithdrawn,
      'hui_term_id': huiTermId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toMapCreate() {
    final map = <String, dynamic>{
      'hui_id': huiId,
      'user_id': userId,
      'is_withdrawn': isWithdrawn,
    };
    return map;
  }

  Map<String, dynamic> toMapUpdate() {
    final map = <String, dynamic>{};
    if (providedFields.contains('is_withdrawn')) {
      map['is_withdrawn'] = isWithdrawn;
    }
    if (providedFields.contains('hui_term_id')) {
      map['hui_term_id'] = huiTermId;
    }
    return map;
  }

  Map<String, dynamic> toMapMarkAsWithdrawn(int termId) {
    return {
      'is_withdrawn': 1,
      'hui_term_id': termId,
    };
  }
}
