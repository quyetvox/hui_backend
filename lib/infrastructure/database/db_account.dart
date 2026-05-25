import 'package:hui_backend/domain/models/account/account_model.dart';
import 'package:hui_backend/domain/models/user/user_model.dart';
import 'package:hui_backend/infrastructure/core/database/query_builder_v2.dart';
import 'package:hui_backend/infrastructure/database/db_user.dart';

class DBAccount {
  DBAccount._privateConstructor();
  static const String tableName = 'account';
  static final DBAccount instance = DBAccount._privateConstructor();

  Future<Map<String, dynamic>?> fetchById(int id) async {
    try {
      return await QueryBuilder('$tableName a')
          .select(['a.*'])
          .whereEq('a.id', id)
          .first();
    } catch (e) {
      throw Exception('DBAccount fetchById error: $e');
    }
  }

  Future<Map<String, dynamic>?> fetchByUserId(int userId) async {
    try {
      return await QueryBuilder('$tableName a')
          .select(['a.*'])
          .whereEq('a.user_id', userId)
          .first();
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> fetchForLogin(String sdt) async {
    try {
      // Find the account and user details matching phone (sdt)
      return await QueryBuilder('$tableName a')
          .select([
            'a.id as account_id',
            'a.user_id as id',
            'a.password_hash',
            'u.name',
            'u.role',
            'u.sdt',
            'u.email',
            'u.address'
          ])
          .join('${DBUser.tableName} u', 'a.user_id = u.id')
          .whereOrEq('u.sdt', sdt)
          .whereOrEq('u.email', sdt)
          .first();
    } catch (e) {
      return null;
    }
  }

  Future<String> fetchSessionByUserId(int userId) async {
    try {
      final session = await QueryBuilder(tableName)
          .select(['access_token'])
          .whereEq('user_id', userId)
          .first();
      return (session?['access_token'] as String?) ?? '';
    } catch (e) {
      return '';
    }
  }

  ///update access_token
  Future<bool> updateAccessToken({
    required int userId,
    String? accessToken,
  }) async {
    try {
      return await QueryBuilder(tableName).whereEq('user_id', userId).update({
        'access_token': accessToken,
      }).execute();
    } catch (e) {
      throw Exception('DBAccount updateAccessToken error: $e');
    }
  }

  Future<int> registerTransaction({
    required MUser user,
    required MAccount account,
  }) async {
    try {
      return await QueryBuilder.transaction<int>((conn) async {
        // 1. Insert user profile
        final userId = await QueryBuilder(DBUser.tableName)
            .useConnection(conn)
            .insert(user.toMapCreate())
            .insertGetId();

        if (userId <= 0) {
          throw Exception('RegisterTransaction: user insert failed!');
        }

        // 2. Insert credential account
        final accountWithUserId = MAccount(
          id: account.id,
          userId: userId,
          role: account.role,
          passwordHash: account.passwordHash,
          createdAt: account.createdAt,
          updatedAt: account.updatedAt,
        );

        final accountCreated = await QueryBuilder(tableName)
            .useConnection(conn)
            .insert(accountWithUserId.toMapCreate())
            .execute();

        if (!accountCreated) {
          throw Exception('RegisterTransaction: account insert failed!');
        }

        return userId;
      });
    } catch (e) {
      throw Exception('DBAccount.registerTransaction failed: $e');
    }
  }
}
