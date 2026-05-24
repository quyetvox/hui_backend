import 'package:hui_backend/domain/tools/extention_helper.dart';

class MHuiTerm {
  final int id;
  final int huiId;
  final int termNumber;
  final num bidAmount;
  final DateTime dueDate;
  final int? huiUserId;
  final int? userId;
  final String? userName;
  final int status; // 1 - pending, 2 - closed
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Set<String> providedFields;

  MHuiTerm({
    required this.id,
    required this.huiId,
    required this.termNumber,
    required this.bidAmount,
    required this.dueDate,
    this.huiUserId,
    this.userId,
    this.userName,
    this.status = 1,
    this.createdAt,
    this.updatedAt,
    this.providedFields = const {},
  });

  factory MHuiTerm.fromMap(Map<String, dynamic> map) {
    return MHuiTerm(
      id: map['id'].toString().stringToInt(),
      huiId: map['hui_id'].toString().stringToInt(),
      termNumber: map['term_number'].toString().stringToInt(),
      bidAmount: map['bid_amount'].toString().stringToNum,
      dueDate: map['due_date']?.toString().stringToDateTime ?? DateTime.now(),
      huiUserId: map['hui_user_id']?.toString().stringToInt(),
      userId: map['user_id']?.toString().stringToInt(),
      userName: map['user_name']?.toString() ?? '',
      status: int.tryParse(map['status']?.toString() ?? '1') ?? 1,
      createdAt: map['created_at']?.toString().stringToDateTime,
      updatedAt: map['updated_at']?.toString().stringToDateTime,
      providedFields: {
        if (map.containsKey('hui_user_id')) 'hui_user_id',
        if (map.containsKey('status')) 'status',
        if (map.containsKey('due_date')) 'due_date',
        if (map.containsKey('bid_amount')) 'bid_amount',
      },
    );
  }

  Map<String, dynamic> toMapResponse() {
    return {
      'id': id,
      'hui_id': huiId,
      'term_number': termNumber,
      'bid_amount': bidAmount,
      'due_date': dueDate.dateToString,
      'hui_user_id': huiUserId,
      'user_id': userId,
      'user_name': userName,
      'status': status,
      'created_at': createdAt?.dateToString,
      'updated_at': updatedAt?.dateToString,
    };
  }

  Map<String, dynamic> toMapCreate() {
    final map = <String, dynamic>{
      'hui_id': huiId,
      'term_number': termNumber,
      'due_date': dueDate.dateToString,
      'status': status,
    };
    return map;
  }

  Map<String, dynamic> toMapUpdate() {
    final map = <String, dynamic>{};
    if (providedFields.contains('hui_user_id')) {
      map['hui_user_id'] = huiUserId;
    }
    if (providedFields.contains('status')) {
      map['status'] = status;
    }
    if (providedFields.contains('due_date')) {
      map['due_date'] = dueDate.dateToString;
    }
    if (providedFields.contains('bid_amount')) {
      map['bid_amount'] = bidAmount;
    }
    return map;
  }

  Map<String, dynamic> toMapCloseTerm(int huiUserId, num bidAmount) {
    return {
      'hui_user_id': huiUserId,
      'status': 2,
      'bid_amount': bidAmount,
    };
  }
}
