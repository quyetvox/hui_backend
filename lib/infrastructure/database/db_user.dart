import 'package:hui_backend/domain/models/user/user_model.dart';
import 'package:hui_backend/infrastructure/core/database/query_builder_v2.dart';

class DBUser {
  DBUser._privateConstructor();
  static const String tableName = 'user';
  static final DBUser instance = DBUser._privateConstructor();

  Future<Map<String, dynamic>?> fetchById(int id) async {
    try {
      return await QueryBuilder('$tableName ct')
          .select(['ct.*'])
          .whereEq('ct.id', id)
          .first();
    } catch (e) {
      throw Exception('DBUser fetchById error: $e');
    }
  }

  Future<List<dynamic>> fetchMembers(int id) async {
    try {
      return await QueryBuilder('$tableName ct')
          .select(['ct.*'])
          .whereEq('ct.created_by', id)
          .get();
    } catch (e) {
      throw Exception('DBUser fetchById error: $e');
    }
  }

  Future<Map<String, dynamic>?> fetchByPhone(String sdt) async {
    try {
      return await QueryBuilder('$tableName ct')
          .select(['ct.*'])
          .whereEq('ct.sdt', sdt)
          .first();
    } catch (e) {
      return null;
    }
  }

  Future<bool> create(MUser user, {dynamic connection}) async {
    try {
      return await QueryBuilder(tableName)
          .useConnection(connection)
          .insert(user.toMapCreate())
          .execute();
    } catch (e) {
      throw Exception('DBUser create error: $e');
    }
  }

  Future<dynamic> me(int id) async {
    try {
      return await QueryBuilder('$tableName ct')
          .select(['ct.*'])
          .whereEq('ct.id', id)
          .first();
    } catch (e) {
      throw Exception('DBUser me error: $e');
    }
  }
}
