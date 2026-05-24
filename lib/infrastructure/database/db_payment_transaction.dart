import 'package:hui_backend/domain/models/transaction/payment_transaction_model.dart';
import 'package:hui_backend/infrastructure/core/database/query_builder_v2.dart';

class DBPaymentTransaction {
  DBPaymentTransaction._privateConstructor();
  static const String tableName = 'payment_transaction';
  static final DBPaymentTransaction instance = DBPaymentTransaction._privateConstructor();

  Future<List<Map<String, dynamic>>> fetchByBillId(int billId) async {
    try {
      return await QueryBuilder('$tableName pt')
          .select(['pt.*'])
          .whereEq('pt.user_term_bill_id', billId)
          .orderBy('pt.created_at', ascending: false)
          .get();
    } catch (e) {
      throw Exception('DBPaymentTransaction fetchByBillId error: $e');
    }
  }

  Future<int> create(MPaymentTransaction txn, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .insert(txn.toMapCreate())
          .insertGetId();
    } catch (e) {
      throw Exception('DBPaymentTransaction create error: $e');
    }
  }
}
