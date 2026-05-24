// ignore_for_file: strict_raw_type

import 'dart:async';
import 'package:hui_backend/domain/core/network/response_mode.dart';
import 'package:hui_backend/domain/models/account/account_model.dart';
import 'package:hui_backend/domain/models/user/user_model.dart';
import 'package:hui_backend/domain/tools/logger.dart';
import 'package:hui_backend/infrastructure/database/db_account.dart';
import 'package:hui_backend/infrastructure/database/db_user.dart';
import 'package:hui_backend/infrastructure/services/hasher_service.dart';
import 'package:hui_backend/infrastructure/services/jwt_service.dart';

class AppAuth {
  AppAuth._();
  static final AppAuth instance = AppAuth._();

  Future<MResponse> login({
    required String sdt,
    required String password,
  }) async {
    try {
      if (sdt.isEmpty || password.isEmpty) {
        return MResponse(success: false, message: 'Số điện thoại và mật khẩu không được để trống!');
      }

      final accountData = await DBAccount.instance.fetchForLogin(sdt);
      if (accountData == null) {
        return MResponse(success: false, message: 'Số điện thoại hoặc mật khẩu không chính xác!');
      }

      final storedHash = accountData['password_hash']?.toString() ?? '';
      if (!HasherService.checkPassword(password, storedHash)) {
        return MResponse(success: false, message: 'Số điện thoại hoặc mật khẩu không chính xác!');
      }

      // Convert user data
      final userInfo = MUser.fromMap(accountData);

      // Generate JWT Access Token
      final token = JWTService.sign(userInfo.id, userInfo.role);

      return MResponse(
        message: 'Đăng nhập thành công!',
        data: {
          ...userInfo.toMapResponse(),
          'access_token': token,
        },
      );
    } catch (e) {
      unawaited(Logger.instance.logException('AppAuth.login', e));
      return MResponse(success: false, message: 'Lỗi đăng nhập: $e');
    }
  }

  Future<MResponse> register({
    required String name,
    required String sdt,
    required String password,
    required String email,
    required String address,
  }) async {
    try {
      if (name.isEmpty || sdt.isEmpty || password.isEmpty) {
        return MResponse(success: false, message: 'Họ tên, số điện thoại, mật khẩu không được để trống!');
      }

      final existingUser = await DBUser.instance.fetchByPhone(sdt);
      if (existingUser != null) {
        return MResponse(success: false, message: 'Số điện thoại này đã được đăng ký trên hệ thống!');
      }

      final passwordHash = HasherService.hashPassword(password);

      final user = MUser(
        id: 0,
        name: name,
        sdt: sdt,
        email: email,
        address: address,
      );

      final account = MAccount(
        id: 0,
        userId: 0,
        role: 'client',
        passwordHash: passwordHash,
      );

      final newUserId = await DBAccount.instance.registerTransaction(
        user: user,
        account: account,
      );

      if (newUserId <= 0) {
        return MResponse(success: false, message: 'Đăng ký tài khoản thất bại!');
      }

      final createdUser = MUser(
        id: newUserId,
        name: name,
        sdt: sdt,
        email: email,
        address: address,
      );

      return MResponse(
        message: 'Đăng ký thành công!',
        data: createdUser.toMapResponse(),
      );
    } catch (e) {
      unawaited(Logger.instance.logException('AppAuth.register', e));
      return MResponse(success: false, message: 'Lỗi đăng ký tài khoản: $e');
    }
  }
}
