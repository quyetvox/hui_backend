import 'package:hui_backend/domain/models/hui/hui_cycle_model.dart';
import 'package:hui_backend/infrastructure/core/database/query_builder_v2.dart';

class DBHuiCycle {
  DBHuiCycle._privateConstructor();
  static const String tableName = 'hui_cycle';
  static final DBHuiCycle instance = DBHuiCycle._privateConstructor();

  Future<Map<String, dynamic>?> fetchById(int id) async {
    try {
      return await QueryBuilder('$tableName c')
          .select(['c.*'])
          .whereEq('c.id', id)
          .first();
    } catch (e) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchAll() async {
    try {
      return await QueryBuilder('$tableName c')
          .select(['c.*'])
          .get();
    } catch (e) {
      throw Exception('DBHuiCycle fetchAll error: $e');
    }
  }

  Future<int> create(MHuiCycle cycle, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .insert(cycle.toMapCreate())
          .insertGetId();
    } catch (e) {
      throw Exception('DBHuiCycle create error: $e');
    }
  }

  Future<bool> update(int id, Map<String, dynamic> data, {dynamic connection}) async {
    try {
      final builder = QueryBuilder(tableName);
      if (connection != null) builder.useConnection(connection);
      return await builder.whereEq('id', id).update(data).execute();
    } catch (e) {
      throw Exception('DBHuiCycle update error: $e');
    }
  }

  Future<bool> delete(int id, {dynamic connection}) async {
    try {
      final builder = QueryBuilder(tableName);
      if (connection != null) builder.useConnection(connection);
      return await builder.whereEq('id', id).delete().execute();
    } catch (e) {
      throw Exception('DBHuiCycle delete error: $e');
    }
  }
}
