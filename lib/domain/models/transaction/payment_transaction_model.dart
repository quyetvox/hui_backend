import 'package:hui_backend/domain/tools/extention_helper.dart';

class MPaymentTransaction {
  final int id;
  final int userTermBillId;
  final num amount;
  final int type; // 'payment', 'penalty', 'commission'
  final String? note;
  final DateTime? createdAt;

  MPaymentTransaction({
    required this.userTermBillId,
    required this.amount,
    required this.type,
    this.id = 0,
    this.note,
    this.createdAt,
  });

  factory MPaymentTransaction.fromMap(Map<String, dynamic> map) {
    return MPaymentTransaction(
      id: int.tryParse(map['id']?.toString() ?? '0') ?? 0,
      userTermBillId:
          int.tryParse(map['user_term_bill_id']?.toString() ?? '0') ?? 0,
      amount: int.tryParse(map['amount']?.toString() ?? '0') ?? 0,
      type: map['type'].toString().stringToInt(defaultValue: 1),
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
    };
  }

  Map<String, dynamic> toMapCreate() {
    return {
      'user_term_bill_id': userTermBillId,
      'amount': amount,
      'type': type,
      'note': note,
    };
  }
}
