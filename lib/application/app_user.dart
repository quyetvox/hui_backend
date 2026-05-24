import 'dart:async';

import 'package:hui_backend/domain/core/network/response_mode.dart';
import 'package:hui_backend/domain/models/user/user_model.dart';
import 'package:hui_backend/domain/tools/logger.dart';
import 'package:hui_backend/infrastructure/database/db_user.dart';

class AppUser {
  AppUser._();
  static final AppUser instance = AppUser._();

  Future<MResponse> me(int userId) async {
    try {
      final profile = await DBUser.instance.fetchById(userId);
      if (profile == null) {
        return MResponse(
            success: false, message: 'Không tìm thấy thông tin tài khoản!');
      }

      final userProfile = MUser.fromMap(profile);
      return MResponse(
        message: 'Lấy thông tin tài khoản thành công!',
        data: userProfile.toMapResponse(),
      );
    } catch (e) {
      unawaited(Logger.instance.logException('AppUser.getProfile', e));
      return MResponse(
          success: false, message: 'Lỗi lấy thông tin tài khoản: $e');
    }
  }

  Future<MResponse> fetchMembers(int id) async {
    try {
      final datas = await DBUser.instance.fetchMembers(id);
      final users = datas
          .map((data) => MUser.fromMap(data as Map<String, dynamic>))
          .toList();
      return MResponse(data: users.map((u) => u.toMapResponse()).toList());
    } catch (e) {
      unawaited(Logger.instance.logException('AppUser.fetchMembers', e));
      return MResponse(
          success: false,
          statusCode: 404,
          message: 'Lỗi lấy danh sách thành viên: $e',
          data: []);
    }
  }

  Future<MResponse> createUser(int id, Map<String, dynamic> body) async {
    try {
      final newUser = MUser.fromMap(body);
      if (newUser.isInvalid()) {
        return MResponse(
          success: false,
          message: 'Dữ liệu thành viên không hợp lệ!',
          statusCode: 400,
        );
      }
      newUser.createdBy = id;
      final res = await DBUser.instance.create(newUser);
      if (res) {
        return MResponse(message: 'Tạo thành viên thành công!');
      }
      return MResponse(success: false, message: 'Tạo thành viên thất bại!');
    } catch (e) {
      unawaited(Logger.instance.logException('AppUser.createUser', e));
      return MResponse(success: false, message: 'Lỗi tạo thành viên: $e');
    }
  }
}
