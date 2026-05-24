import 'package:hui_backend/domain/models/hui/hui_model.dart';
import 'package:hui_backend/infrastructure/core/database/query_builder_v2.dart';

class DBHui {
  DBHui._privateConstructor();
  static const String tableName = 'hui';
  static final DBHui instance = DBHui._privateConstructor();

  Future<Map<String, dynamic>?> fetchById(int id) async {
    try {
      return await QueryBuilder('$tableName ct')
          .select(['ct.*'])
          .whereEq('ct.id', id)
          .first();
    } catch (e) {
      throw Exception('DBHui fetchById error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchByUserId(int userId) async {
    try {
      return await QueryBuilder('$tableName ct')
          .select(['ct.*'])
          .whereEq('ct.created_by', userId)
          .orderBy('ct.start_date', ascending: false)
          .get();
    } catch (e) {
      throw Exception('DBHui fetchAll error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchAll() async {
    try {
      return await QueryBuilder('$tableName ct').select(['ct.*']).get();
    } catch (e) {
      throw Exception('DBHui fetchAll error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> fetchByStatus(int status) async {
    try {
      return await QueryBuilder('$tableName ct')
          .select(['ct.*'])
          .whereEq('ct.status', status)
          .get();
    } catch (e) {
      throw Exception('DBHui fetchByStatus error: $e');
    }
  }

  Future<int> create(Map<String, dynamic> params, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .insert(params)
          .insertGetId();
    } catch (e) {
      throw Exception('DBHui create error: $e');
    }
  }

  Future<bool> update(MHui hui, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .whereEq('id', hui.id)
          .update(hui.toMapUpdate())
          .execute();
    } catch (e) {
      throw Exception('DBHui update error: $e');
    }
  }

  Future<bool> updateStatus(int id, int status, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .whereEq('id', id)
          .update({'status': status}).execute();
    } catch (e) {
      throw Exception('DBHui updateStatus error: $e');
    }
  }
}
