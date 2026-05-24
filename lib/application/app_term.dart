import 'dart:async';

import 'package:hui_backend/domain/core/network/response_mode.dart';
import 'package:hui_backend/domain/models/hui/hui_term_model.dart';
import 'package:hui_backend/domain/tools/logger.dart';
import 'package:hui_backend/infrastructure/database/db_hui_term.dart';

class AppTerm {
  AppTerm._();
  static final AppTerm instance = AppTerm._();

  Future<MResponse> listTermsByHuiId(int huiId) async {
    try {
      final res = await DBHuiTerm.instance.fetchByHuiId(huiId);
      final terms = res.map(MHuiTerm.fromMap).toList();
      return MResponse(data: terms.map((t) => t.toMapResponse()).toList());
    } catch (e) {
      unawaited(Logger.instance.logException('AppTerm.listTermsByHuiId', e));
      return MResponse(
          success: false, message: 'Lỗi lấy danh sách kỳ hạn', data: [], statusCode: 404);
    }
  }

  Future<List<MHuiTerm>> listTermsByHuiIdInternal(int huiId) async {
    try {
      final res = await DBHuiTerm.instance.fetchByHuiId(huiId);
      return res.map(MHuiTerm.fromMap).toList();
    } catch (e) {
      unawaited(Logger.instance.logException('AppTerm.listTermsByHuiIdInternal', e));
      return [];
    }
  }
}
