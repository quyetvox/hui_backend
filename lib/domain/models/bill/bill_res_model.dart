import 'package:hui_backend/domain/tools/extention_helper.dart';

class MBillTermRes {
  final int id;
  final int huiTermId;
  final int huiUserId;
  final num expectedAmount;
  final num penaltyAmount;
  final num totalBidAmount;
  final num remainingAmount;
  final num commissionAmount;
  final num bidAmount;
  final int isWithdrawn;
  final int type;
  final int status;
  final String? createdAt;
  final String? updatedAt;
  final int createdBy;
  final int termNumber;
  final String dueDate;
  final int huiId;
  final String huiName;
  final num priceBefore;
  final String userIds;
  final int userId;
  final String userName;

  MBillTermRes({
    required this.id,
    required this.huiTermId,
    required this.huiUserId,
    required this.expectedAmount,
    required this.penaltyAmount,
    required this.totalBidAmount,
    required this.remainingAmount,
    required this.commissionAmount,
    required this.bidAmount,
    required this.isWithdrawn,
    required this.type,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    required this.termNumber,
    required this.dueDate,
    required this.huiId,
    required this.huiName,
    required this.priceBefore,
    required this.userIds,
    required this.userId,
    required this.userName,
  });

  factory MBillTermRes.fromMap(Map<String, dynamic> map) {
    return MBillTermRes(
      id: map['id'].toString().stringToInt(),
      huiTermId: map['hui_term_id'].toString().stringToInt(),
      huiUserId: map['hui_user_id'].toString().stringToInt(),
      expectedAmount: map['expected_amount'].toString().stringToNum,
      penaltyAmount: map['penalty_amount'].toString().stringToNum,
      totalBidAmount: map['total_bid_amount'].toString().stringToNum,
      remainingAmount: map['remaining_amount'].toString().stringToNum,
      commissionAmount: map['commission_amount'].toString().stringToNum,
      bidAmount: map['bid_amount'].toString().stringToNum,
      isWithdrawn: map['is_withdrawn'].toString().stringToInt(),
      type: map['type'].toString().stringToInt(),
      status: map['status'].toString().stringToInt(),
      createdAt: map['created_at']?.toString() ?? '',
      updatedAt: map['updated_at']?.toString() ?? '',
      createdBy: map['created_by'].toString().stringToInt(),
      termNumber: map['term_number'].toString().stringToInt(),
      dueDate: map['due_date']?.toString() ?? '',
      huiId: map['hui_id'].toString().stringToInt(),
      huiName: map['hui_name']?.toString() ?? '',
      priceBefore: map['price_before'].toString().stringToNum,
      userIds: map['user_ids']?.toString() ?? '',
      userId: map['user_id'].toString().stringToInt(),
      userName: map['user_name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMapResponse() => {
        'id': id,
        'hui_term_id': huiTermId,
        'hui_user_id': huiUserId,
        'expected_amount': expectedAmount,
        'penalty_amount': penaltyAmount,
        'total_bid_amount': totalBidAmount,
        'remaining_amount': remainingAmount,
        'commission_amount': commissionAmount,
        'bid_amount': bidAmount,
        'is_withdrawn': isWithdrawn,
        'type': type,
        'status': status,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'created_by': createdBy,
        'term_number': termNumber,
        'due_date': dueDate,
        'hui_id': huiId,
        'hui_name': huiName,
        'price_before': priceBefore,
        'user_ids': userIds,
        'user_id': userId,
        'user_name': userName,
      };
}
