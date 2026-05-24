import 'package:hui_backend/domain/tools/extention_helper.dart';

class MPaymentTransaction {
  final int id;
  final int userTermBillId;
  final int amount;
  final String type; // 'payment', 'penalty', 'commission'
  final String? note;
  final DateTime? createdAt;

  MPaymentTransaction({
    required this.id,
    required this.userTermBillId,
    required this.amount,
    required this.type,
    this.note,
    this.createdAt,
  });

  factory MPaymentTransaction.fromMap(Map<String, dynamic> map) {
    return MPaymentTransaction(
      id: int.tryParse(map['id']?.toString() ?? '0') ?? 0,
      userTermBillId: int.tryParse(map['user_term_bill_id']?.toString() ?? '0') ?? 0,
      amount: int.tryParse(map['amount']?.toString() ?? '0') ?? 0,
      type: map['type']?.toString() ?? 'payment',
      note: map['note']?.toString(),
      createdAt: map['created_at']?.toString().stringToDateTime,
    );
  }

  Map<String, dynamic> toMapResponse() {
    return {
      'id': id,
      'user_term_bill_id': userTermBillId,
      'amount': amount,
      'type': type,
      'note': note,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toMapCreate() {
    final map = <String, dynamic>{
      'user_term_bill_id': userTermBillId,
      'amount': amount,
      'type': type,
      'note': note,
    };
    if (id > 0) {
      map['id'] = id;
    }
    return map;
  }
}
