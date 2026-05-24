import 'package:hui_backend/domain/models/hui/hui_term_model.dart';
import 'package:hui_backend/infrastructure/core/database/query_builder_v2.dart';
import 'package:hui_backend/infrastructure/database/db_hui_user.dart';
import 'package:hui_backend/infrastructure/database/db_user.dart';

class DBHuiTerm {
  DBHuiTerm._privateConstructor();
  static const String tableName = 'hui_term';
  static final DBHuiTerm instance = DBHuiTerm._privateConstructor();

  Future<List<Map<String, dynamic>>> fetchByHuiId(int huiId) async {
    try {
      return await QueryBuilder('$tableName t')
          .select(['t.*', 'u.name as user_name, u.id as user_id'])
          .join('${DBHuiUser.tableName} hu', 't.hui_user_id = hu.id')
          .join('${DBUser.tableName} u', 'hu.user_id = u.id')
          .whereEq('t.hui_id', huiId)
          .orderBy('t.term_number')
          .get();
    } catch (e) {
      throw Exception('DBHuiTerm fetchByHuiId error: $e');
    }
  }

  Future<Map<String, dynamic>?> fetchById(int id) async {
    try {
      return await QueryBuilder('$tableName t')
          .select(['t.*'])
          .whereEq('t.id', id)
          .first();
    } catch (e) {
      return null;
    }
  }

  Future<int> create(MHuiTerm term, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .insert(term.toMapCreate())
          .insertGetId();
    } catch (e) {
      throw Exception('DBHuiTerm create error: $e');
    }
  }

  Future<bool> createMany(List<Map<String, dynamic>> listData,
      {dynamic connection}) async {
    try {
      final builder = QueryBuilder(tableName);
      if (connection != null) builder.useConnection(connection);
      return await builder.insertMany(listData).execute();
    } catch (e) {
      throw Exception('DBHuiTerm createMany error: $e');
    }
  }

  Future<bool> update(MHuiTerm term, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .whereEq('id', term.id)
          .update(term.toMapUpdate())
          .execute();
    } catch (e) {
      throw Exception('DBHuiTerm update error: $e');
    }
  }

  Future<bool> closeTerm(int id, Map<String, dynamic> params,
      {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .whereEq('id', id)
          .update(params)
          .execute();
    } catch (e) {
      throw Exception('DBHuiTerm closeTerm error: $e');
    }
  }
}
