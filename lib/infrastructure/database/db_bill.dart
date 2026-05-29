import 'package:hui_backend/domain/models/bill/user_term_bill_model.dart';
import 'package:hui_backend/infrastructure/core/database/query_builder_v2.dart';

class DBBill {
  DBBill._privateConstructor();
  static const String tableName = 'user_term_bill';
  static final DBBill instance = DBBill._privateConstructor();

  Future<Map<String, dynamic>?> fetchById(int id) async {
    try {
      return await QueryBuilder('$tableName b')
          .select(['b.*'])
          .whereEq('b.id', id)
          .first();
    } catch (e) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchByHuiUserId(int huiUserId) async {
    try {
      return await QueryBuilder('$tableName b')
          .select(['b.*', 't.term_number', 't.due_date', 'h.name as hui_name'])
          .join('hui_term t', 'b.hui_term_id = t.id')
          .join('hui h', 't.hui_id = h.id')
          .whereEq('b.hui_user_id', huiUserId)
          .orderBy('t.term_number')
          .get();
    } catch (e) {
      throw Exception('DBBill fetchByHuiUserId error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchBillsByHuiUserId(int userId) async {
    try {
      return await QueryBuilder('$tableName b')
          .select(['b.*', 't.term_number', 't.due_date', 'h.name as hui_name'])
          .join('hui_term t', 'b.hui_term_id = t.id')
          .join('hui h', 't.hui_id = h.id')
          .orderBy('t.term_number')
          .get();
    } catch (e) {
      throw Exception('DBBill fetchByHuiId error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchByUserId(int id) async {
    try {
      return await QueryBuilder('$tableName b')
          .select([
            'b.*',
            'ht.term_number',
            'ht.due_date',
            'ht.bid_amount',
            'hu.hui_id',
            'hu.is_withdrawn',
            'h.name as hui_name',
            'h.price_before',
            'h.commission_amount',
            'h.user_ids',
            'u.id as user_id',
            'u.name as user_name',
          ])
          .join('hui_term ht', 'b.hui_term_id = ht.id')
          .join('hui_user hu', 'b.hui_user_id = hu.id')
          .join('hui h', 'hu.hui_id = h.id')
          .join('user u', 'hu.user_id = u.id')
          .whereEq('hu.user_id', id)
          .whereEq('h.status', 2)
          .orderBy('ht.due_date')
          .orderBy('hu.hui_id', ascending: false)
          .get();
    } catch (e) {
      throw Exception('DBBill fetchByUserId error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchByHuiId(int id) async {
    try {
      return await QueryBuilder('$tableName b')
          .select([
            'b.*',
            'ht.term_number',
            'ht.due_date',
            'ht.bid_amount',
            'hu.hui_id',
            'hu.is_withdrawn',
            'h.name as hui_name',
            'h.price_before',
            'h.commission_amount',
            'h.user_ids',
            'u.id as user_id',
            'u.name as user_name',
          ])
          .join('hui_term ht', 'b.hui_term_id = ht.id')
          .join('hui_user hu', 'b.hui_user_id = hu.id')
          .join('hui h', 'hu.hui_id = h.id')
          .join('user u', 'hu.user_id = u.id')
          .whereEq('hu.hui_id', id)
          .orderBy('ht.term_number')
          .get();
    } catch (e) {
      throw Exception('DBBill fetchByHuiId error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchUnpaidOverdueBills() async {
    try {
      return await QueryBuilder('$tableName b')
          .select(['b.*', 't.due_date', 'h.late_fee_type', 'h.late_fee_amount'])
          .join('hui_term t', 'b.hui_term_id = t.id')
          .join('hui h', 't.hui_id = h.id')
          .whereIn('b.status', [1, 2, 4]) // 1: unpaid, 2: partial, 4: late
          .where('t.due_date', '<=',
              DateTime.now().toIso8601String().substring(0, 10))
          .get();
    } catch (e) {
      throw Exception('DBBill fetchUnpaidOverdueBills error: $e');
    }
  }

  Future<int> create(MUserTermBill bill, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .insert(bill.toMapCreate())
          .insertGetId();
    } catch (e) {
      throw Exception('DBBill create error: $e');
    }
  }

  Future<bool> createMany(List<Map<String, dynamic>> listData,
      {dynamic connection}) async {
    try {
      final builder = QueryBuilder(tableName);
      if (connection != null) builder.useConnection(connection);
      return await builder.insertMany(listData).execute();
    } catch (e) {
      throw Exception('DBBill createMany error: $e');
    }
  }

  Future<bool> update(MUserTermBill bill, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .whereEq('id', bill.id)
          .update(bill.toMapUpdate())
          .execute();
    } catch (e) {
      throw Exception('DBBill update error: $e');
    }
  }

  Future<bool> updatePaidStatus(int id, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .whereEq('id', id)
          .update({'status': 3})
          .execute();
    } catch (e) {
      throw Exception('DBBill setPaidStatus error: $e');
    }
  }

  Future<bool> updatePaymentProgress(
    int id,
    int paidAmount,
    int penaltyAmount,
    int status, {
    dynamic connection,
  }) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .whereEq('id', id)
          .update({
        'remaining_amount': paidAmount,
        'penalty_amount': penaltyAmount,
        'status': status,
      }).execute();
    } catch (e) {
      throw Exception('DBBill updatePaymentProgress error: $e');
    }
  }
}
