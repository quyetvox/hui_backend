import 'package:hui_backend/domain/models/hui/hui_user_model.dart';
import 'package:hui_backend/infrastructure/core/database/query_builder_v2.dart';

class DBHuiUser {
  DBHuiUser._privateConstructor();
  static const String tableName = 'hui_user';
  static final DBHuiUser instance = DBHuiUser._privateConstructor();

  Future<List<Map<String, dynamic>>> fetchByHuiId(int huiId) async {
    try {
      return await QueryBuilder('$tableName hu')
          .select(['hu.*', 'u.name', 'u.sdt', 'u.email', 'u.address'])
          .join('user u', 'hu.user_id = u.id')
          .whereEq('hu.hui_id', huiId)
          .get();
    } catch (e) {
      throw Exception('DBHuiUser fetchByHuiId error: $e');
    }
  }

  Future<Map<String, dynamic>?> fetchByHuiAndUser(int huiId, int userId) async {
    try {
      return await QueryBuilder('$tableName hu')
          .select(['hu.*'])
          .whereEq('hu.hui_id', huiId)
          .whereEq('hu.user_id', userId)
          .first();
    } catch (e) {
      return null;
    }
  }

  Future<int> create(MHuiUser huiUser, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .insert(huiUser.toMapCreate())
          .insertGetId();
    } catch (e) {
      throw Exception('DBHuiUser create error: $e');
    }
  }

  Future<bool> createMany(List<Map<String, dynamic>> listData,
      {dynamic connection}) async {
    try {
      final builder = QueryBuilder(tableName);
      if (connection != null) builder.useConnection(connection);
      return await builder.insertMany(listData).execute();
    } catch (e) {
      throw Exception('DBHuiUser createMany error: $e');
    }
  }

  Future<bool> delete(int id, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .whereEq('id', id)
          .delete()
          .execute();
    } catch (e) {
      throw Exception('DBHuiUser delete error: $e');
    }
  }

  Future<bool> markAsWithdrawn(int id, Map<String, dynamic> params,
      {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .whereEq('id', id)
          .update(params)
          .execute();
    } catch (e) {
      throw Exception('DBHuiUser markAsWithdrawn error: $e');
    }
  }
}
