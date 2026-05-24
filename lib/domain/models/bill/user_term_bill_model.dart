import 'package:hui_backend/domain/tools/extention_helper.dart';

class MUserTermBill {
  final int id;
  final int huiTermId;
  final int huiUserId;
  final int type; //1 - recieve, 0 -> pay
  num expectedAmount;
  num penaltyAmount;
  num remainingAmount;
  num totalBidAmount;
  final int status; // 1 - unpaid, 2 - partial, 3 - paid, 4 - late
  final DateTime? createdAt;
  final DateTime? updatedAt;
  int createdBy;

  Set<String> providedFields;

  MUserTermBill({
    required this.huiTermId,
    required this.huiUserId,
    required this.expectedAmount,
    this.id = 0,
    this.type = 1,
    this.penaltyAmount = 0,
    this.remainingAmount = 0,
    this.totalBidAmount = 0,
    this.status = 1,
    this.createdAt,
    this.updatedAt,
    this.createdBy = 0,
    this.providedFields = const {},
  });

  factory MUserTermBill.fromMap(Map<String, dynamic> map) {
    return MUserTermBill(
      id: map['id'].toString().stringToInt(),
      huiTermId: map['hui_term_id'].toString().stringToInt(),
      huiUserId: map['hui_user_id'].toString().stringToInt(),
      type: map['type'].toString().stringToInt(defaultValue: 1),
      expectedAmount: map['expected_amount'].toString().stringToNum,
      penaltyAmount: map['penalty_amount'].toString().stringToNum,
      remainingAmount: map['remaining_amount'].toString().stringToNum,
      totalBidAmount: map['total_bid_amount'].toString().stringToNum,
      status: map['status'].toString().stringToInt(defaultValue: 1),
      createdAt: map['created_at']?.toString().stringToDateTime,
      updatedAt: map['updated_at']?.toString().stringToDateTime,
      providedFields: {
        if (map.containsKey('penalty_amount')) 'penalty_amount',
        if (map.containsKey('remaining_amount')) 'remaining_amount',
        if (map.containsKey('status')) 'status',
      },
    );
  }

  Map<String, dynamic> toMapResponse() {
    return {
      'id': id,
      'hui_term_id': huiTermId,
      'hui_user_id': huiUserId,
      'type': type,
      'expected_amount': expectedAmount,
      'penalty_amount': penaltyAmount,
      'remaining_amount': remainingAmount,
      'total_bid_amount': totalBidAmount,
      'status': status,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toMapCreate() {
    return {
      'hui_term_id': huiTermId,
      'hui_user_id': huiUserId,
      'type': type,
      'expected_amount': expectedAmount,
      'penalty_amount': penaltyAmount,
      'remaining_amount': remainingAmount,
      'total_bid_amount': totalBidAmount,
      'status': status,
      'created_by': createdBy,
    };
  }

  Map<String, dynamic> toMapUpdate() {
    final map = <String, dynamic>{};
    if (providedFields.contains('penalty_amount')) {
      map['penalty_amount'] = penaltyAmount;
    }
    if (providedFields.contains('remaining_amount')) {
      map['remaining_amount'] = remainingAmount;
    }
    if (providedFields.contains('total_bid_amount')) {
      map['total_bid_amount'] = totalBidAmount;
    }
    return map;
  }
}
