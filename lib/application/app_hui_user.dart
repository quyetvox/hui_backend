import 'dart:async';

import 'package:hui_backend/domain/models/hui/hui_user_model.dart';
import 'package:hui_backend/domain/tools/logger.dart';
import 'package:hui_backend/infrastructure/database/db_hui_user.dart';

class AppHuiUser {
  AppHuiUser._();
  static final AppHuiUser instance = AppHuiUser._();

  Future<List<MHuiUser>> listByHuiId(int huiId) async {
    try {
      final res = await DBHuiUser.instance.fetchByHuiId(huiId);
      return res.map(MHuiUser.fromMap).toList();
    } catch (e) {
      unawaited(Logger.instance.logException('AppHuiUser.listByHuiId', e));
      return [];
    }
  }

  // fetch by hui id internal
  Future<List<MHuiUser>> listByHuiIdInternal(int huiId) async {
    try {
      final res = await DBHuiUser.instance.fetchByHuiId(huiId);
      return res.map(MHuiUser.fromMap).toList();
    } catch (e) {
      unawaited(
          Logger.instance.logException('AppHuiUser.listByHuiIdInternal', e));
      return [];
    }
  }
}
