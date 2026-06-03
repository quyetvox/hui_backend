import 'dart:async';
import 'package:hui_backend/application/app_hui_cycle.dart';
import 'package:hui_backend/domain/core/network/response_mode.dart';
import 'package:hui_backend/domain/models/hui/hui_model.dart';
import 'package:hui_backend/domain/models/hui/hui_term_model.dart';
import 'package:hui_backend/domain/models/hui/hui_user_model.dart';
import 'package:hui_backend/domain/tools/logger.dart';
import 'package:hui_backend/infrastructure/core/database/query_builder_v2.dart';
import 'package:hui_backend/infrastructure/database/db_hui.dart';
import 'package:hui_backend/infrastructure/database/db_hui_term.dart';
import 'package:hui_backend/infrastructure/database/db_hui_user.dart';

class AppHui {
  AppHui._();
  static final AppHui instance = AppHui._();

  Future<MResponse> fetch(int userId) async {
    try {
      final res = await DBHui.instance.fetchByUserId(userId);
      final huis = res.map(MHui.fromMap).toList();
      return MResponse(
        message: 'Lấy danh sách dây hụi thành công!',
        data: huis.map((h) => h.toMapResponse()).toList(),
      );
    } catch (e) {
      unawaited(Logger.instance.logException('AppHui.fetch', e));
      return MResponse(
        success: false,
        message: 'Lỗi lấy danh sách dây hụi: $e',
      );
    }
  }

  Future<MHui?> fetchByIdInternal(int id) async {
    try {
      final res = await DBHui.instance.fetchById(id);
      if (res == null) return null;
      return MHui.fromMap(res);
    } catch (e) {
      unawaited(Logger.instance.logException('AppHui.fetchByIdInternal', e));
      return null;
    }
  }

  Future<MResponse> createHui(Map<String, dynamic> body, int createdBy) async {
    try {
      final request = MHui.fromMap(body);
      request.createdBy = createdBy;
      if (request.canNotCreate) {
        return MResponse(success: false, message: 'Dữ liệu không hợp lệ!');
      }

      final newId = await DBHui.instance.create(request.toMapCreate());
      if (newId <= 0) {
        return MResponse(success: false, message: 'Khởi tạo dây hụi thất bại!');
      }

      return MResponse(
        message: 'Khởi tạo dây hụi thành công!',
      );
    } catch (e) {
      unawaited(Logger.instance.logException('AppHui.createHui', e));
      return MResponse(success: false, message: 'Lỗi tạo dây hụi');
    }
  }

  Future<MResponse> updateHui(int id, Map<String, dynamic> body) async {
    try {
      final request = MHui.fromMap(body);

      if (request.canNotUpdate) {
        return MResponse(
          success: false,
          message:
              'Dữ liệu cập nhật không hợp lệ hoặc không có quyền cập nhật!',
        );
      }

      final hui = await fetchByIdInternal(id);
      if (hui == null) {
        return MResponse(success: false, message: 'Dây hụi không tồn tại!');
      }

      if (hui.status != 1) {
        return MResponse(
          success: false,
          message:
              'Chỉ có thể sửa thông tin khi dây hụi đang ở trạng thái lập (planing)!',
        );
      }

      final success = await QueryBuilder(DBHui.tableName)
          .whereEq('id', id)
          .update(request.toMapUpdate())
          .execute();

      if (!success) {
        return MResponse(success: false, message: 'Cập nhật dây hụi thất bại!');
      }

      return MResponse(
        message: 'Cập nhật dây hụi thành công!',
      );
    } catch (e) {
      unawaited(Logger.instance.logException('AppHui.updateHui', e));
      return MResponse(success: false, message: 'Lỗi cập nhật dây hụi: $e');
    }
  }

  Future<MResponse> addMemberToHui(int huiId, int userId) async {
    try {
      final hui = await AppHui.instance.fetchByIdInternal(huiId);
      if (hui == null) {
        return MResponse(success: false, message: 'Dây hụi không tồn tại!');
      }

      if (hui.status != 1) {
        return MResponse(
          success: false,
          message: 'Không thể thêm thành viên vào dây hụi đã bắt đầu!',
        );
      }

      if (hui.memberIds.contains(userId)) {
        return MResponse(
          success: false,
          message: 'Thành viên đã ở trong dây hụi này!',
        );
      }

      final success = await QueryBuilder.transaction<bool>((conn) async {
        final userIds = hui.addMember(userId);
        await QueryBuilder(DBHui.tableName)
            .useConnection(conn)
            .whereEq('id', huiId)
            .update({
          'user_ids': userIds,
        }).execute();

        return true;
      });

      if (!success) {
        return MResponse(success: false, message: 'Thêm thành viên thất bại!');
      }

      return MResponse(message: 'Thêm thành viên vào dây hụi thành công!');
    } catch (e) {
      unawaited(Logger.instance.logException('AppHui.addMemberToHui', e));
      return MResponse(success: false, message: 'Lỗi thêm thành viên: $e');
    }
  }

  Future<MResponse> removeMemberFromHui(int huiId, int userId) async {
    try {
      final hui = await AppHui.instance.fetchByIdInternal(huiId);
      if (hui == null) {
        return MResponse(success: false, message: 'Dây hụi không tồn tại!');
      }

      if (hui.status != 1) {
        return MResponse(
          success: false,
          message: 'Không thể xoá thành viên khỏi dây vì hụi đã bắt đầu!',
        );
      }

      if (!hui.memberIds.contains(userId)) {
        return MResponse(
          success: false,
          message: 'Thành viên không ở trong dây hụi này!',
        );
      }

      final success = await QueryBuilder.transaction<bool>((conn) async {
        final userIds = hui.removeMember(userId);
        await QueryBuilder(DBHui.tableName)
            .useConnection(conn)
            .whereEq('id', huiId)
            .update({
          'user_ids': userIds,
        }).execute();

        return true;
      });

      if (!success) {
        return MResponse(success: false, message: 'Xoá thành viên thất bại!');
      }

      return MResponse(message: 'Xoá thành viên vào dây hụi thành công!');
    } catch (e) {
      unawaited(Logger.instance.logException('AppHui.removeMemberToHui', e));
      return MResponse(success: false, message: 'Lỗi xóa thành viên: $e');
    }
  }

  Future<MResponse> startHuiCircle(int huiId) async {
    try {
      final huiData = await fetchByIdInternal(huiId);
      if (huiData == null) {
        return MResponse(success: false, message: 'Dây hụi không tồn tại!');
      }

      if (huiData.status != 1) {
        return MResponse(
          success: false,
          message: 'Dây hụi đã bắt đầu hoặc kết thúc!',
        );
      }

      if (huiData.memberIds.isEmpty) {
        return MResponse(
          success: false,
          message: 'Dây hụi đang không có thành viên nào!',
        );
      }

      final success = await QueryBuilder.transaction<bool>((conn) async {
        // Update status of hui to 2 (processing)
        await QueryBuilder(DBHui.tableName)
            .useConnection(conn)
            .whereEq('id', huiId)
            .update({
          'status': 2,
          'start_date': DateTime.now().toIso8601String().substring(0, 10),
        }).execute();

        final huiUsers = <MHuiUser>[];
        final huiTerms = <MHuiTerm>[];
        //generate N hui user and hui term
        var currentDate = DateTime.now();
        final cycleData =
            await AppHuiCycle.instance.fetchByIdInternal(huiData.cycleId);
        if (cycleData == null) {
          throw Exception('Cycle not found');
        }

        for (var i = 0; i < huiData.memberIds.length; i++) {
          final memberId = huiData.memberIds[i];
          if (cycleData.type == 'month') {
            currentDate = DateTime(
              currentDate.year,
              currentDate.month + cycleData.value,
              currentDate.day,
            );
          } else if (cycleData.type == 'week') {
            currentDate = currentDate.add(Duration(days: 7 * cycleData.value));
          } else if (cycleData.type == 'day') {
            currentDate = currentDate.add(Duration(days: cycleData.value));
          } else if (cycleData.type == 'year') {
            currentDate = DateTime(
              currentDate.year + cycleData.value,
              currentDate.month,
              currentDate.day,
            );
          } else {
            currentDate = DateTime(
              currentDate.year,
              currentDate.month + 1,
              currentDate.day,
            );
          }
          huiUsers.add(
            MHuiUser(
              id: 0,
              huiId: huiId,
              userId: memberId,
              isWithdrawn: 0,
            ),
          );
          huiTerms.add(
            MHuiTerm(
              id: 0,
              huiId: huiId,
              termNumber: i + 1,
              bidAmount: 0,
              dueDate: currentDate,
            ),
          );
        }

        await DBHuiUser.instance.createMany(
          huiUsers.map((e) => e.toMapCreate()).toList(),
          connection: conn,
        );
        await DBHuiTerm.instance.createMany(
          huiTerms.map((e) => e.toMapCreate()).toList(),
          connection: conn,
        );

        return true;
      });

      if (!success) {
        return MResponse(
          success: false,
          message: 'Khởi chạy dây hụi thất bại!',
        );
      }

      return MResponse(message: 'Khởi chạy dây hụi thành công!');
    } catch (e) {
      unawaited(Logger.instance.logException('AppHui.startHuiCircle', e));
      return MResponse(success: false, message: 'Lỗi khởi chạy dây hụi: $e');
    }
  }
}
