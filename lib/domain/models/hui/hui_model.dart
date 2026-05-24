import 'package:hui_backend/domain/tools/extention_helper.dart';

class MHui {
  final int id;
  final String name;
  int createdBy;
  final num priceBefore;
  final num priceAfter;
  final num commissionAmount;
  final String lateFeeType; // 'fixed', 'daily', 'none'
  final num lateFeeAmount;
  final String currency; // default 'vnd'
  final int cycleId; // links to hui_cycle.id
  final String userIds; // List member id joined hui
  final int status; // 1 - planing, 2 - processing, 3 - closed, 4 - pending
  final DateTime? startDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Set<String> providedFields;

  List<int> get memberIds => userIds.isEmpty
      ? []
      : userIds.split(',').map((id) => int.tryParse(id) ?? 0).toList();
  // Add member to hui
  String addMember(int memberId) {
    return userIds.isEmpty ? memberId.toString() : '$userIds,$memberId';
  }

  // Remove member from hui
  String removeMember(int memberId) {
    return userIds
        .split(',')
        .where((id) => int.tryParse(id) != memberId)
        .join(',');
  }

  bool get canNotCreate {
    return name.isEmpty ||
        priceBefore <= 0 ||
        priceAfter <= 0 ||
        createdBy <= 0;
  }

  bool get canNotUpdate {
    return id == 0 || name.isEmpty || priceBefore <= 0 || priceAfter <= 0;
  }

  MHui({
    required this.id,
    required this.name,
    required this.createdBy,
    required this.priceBefore,
    required this.priceAfter,
    required this.commissionAmount,
    required this.lateFeeType,
    required this.lateFeeAmount,
    required this.cycleId,
    this.currency = 'vnd',
    this.userIds = '',
    this.status = 1,
    this.startDate,
    this.createdAt,
    this.updatedAt,
    this.providedFields = const {},
  });

  factory MHui.fromMap(Map<String, dynamic> map) {
    return MHui(
      id: map['id'].toString().stringToInt(),
      name: map['name']?.toString() ?? '',
      createdBy: map['created_by'].toString().stringToInt(),
      priceBefore: map['price_before'].toString().stringToNum,
      priceAfter: map['price_after'].toString().stringToNum,
      commissionAmount: map['commission_amount'].toString().stringToNum,
      lateFeeType: map['late_fee_type']?.toString() ?? 'none',
      lateFeeAmount: map['late_fee_amount'].toString().stringToNum,
      currency: map['currency']?.toString() ?? 'vnd',
      cycleId: map['cycle_id'].toString().stringToInt(),
      userIds: map['user_ids']?.toString() ?? '',
      status: map['status'].toString().stringToInt(),
      startDate: map['start_date']?.toString().stringToDateTime,
      createdAt: map['created_at']?.toString().stringToDateTime,
      updatedAt: map['updated_at']?.toString().stringToDateTime,
      providedFields: {
        if (map.containsKey('name')) 'name',
        if (map.containsKey('price_before')) 'price_before',
        if (map.containsKey('price_after')) 'price_after',
        if (map.containsKey('commission_amount')) 'commission_amount',
        if (map.containsKey('late_fee_type')) 'late_fee_type',
        if (map.containsKey('late_fee_amount')) 'late_fee_amount',
        if (map.containsKey('currency')) 'currency',
        if (map.containsKey('cycle_id')) 'cycle_id',
        if (map.containsKey('total_user')) 'total_user',
        if (map.containsKey('status')) 'status',
        if (map.containsKey('start_date')) 'start_date',
      },
    );
  }

  Map<String, dynamic> toMapResponse() {
    return {
      'id': id,
      'name': name,
      'created_by': createdBy,
      'price_before': priceBefore,
      'price_after': priceAfter,
      'commission_amount': commissionAmount,
      'late_fee_type': lateFeeType,
      'late_fee_amount': lateFeeAmount,
      'currency': currency,
      'cycle_id': cycleId,
      'user_ids': userIds,
      'status': status,
      'start_date': startDate?.dateToString,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toMapCreate() {
    return {
      'name': name,
      'created_by': createdBy,
      'price_before': priceBefore,
      'price_after': priceAfter,
      'commission_amount': commissionAmount,
      'cycle_id': cycleId,
    };
  }

  Map<String, dynamic> toMapUpdate() {
    final map = <String, dynamic>{};
    if (providedFields.contains('name')) map['name'] = name;
    if (providedFields.contains('price_before')) {
      map['price_before'] = priceBefore;
    }
    if (providedFields.contains('price_after')) map['price_after'] = priceAfter;
    if (providedFields.contains('commission_amount')) {
      map['commission_amount'] = commissionAmount;
    }
    if (providedFields.contains('currency')) map['currency'] = currency;
    if (providedFields.contains('cycle_id')) map['cycle_id'] = cycleId;
    return map;
  }

  Map<String, dynamic> toMapStart() {
    return {
      'status': 2, // processing
      'start_date': DateTime.now().toIso8601String(),
    };
  }

  Map<String, dynamic> toMapClose() {
    return {
      'status': 3, // closed
    };
  }
}
