import 'dart:async';
import 'package:hui_backend/domain/core/network/response_mode.dart';
import 'package:hui_backend/domain/models/hui/hui_cycle_model.dart';
import 'package:hui_backend/domain/tools/logger.dart';
import 'package:hui_backend/infrastructure/database/db_hui_cycle.dart';

class AppHuiCycle {
  AppHuiCycle._();
  static final AppHuiCycle instance = AppHuiCycle._();

  ///fetch cycle by id
  Future<MHuiCycle?> fetchByIdInternal(int id) async {
    try {
      final cycle = await DBHuiCycle.instance.fetchById(id);
      if (cycle == null) return null;
      return MHuiCycle.fromMap(cycle);
    } catch (e) {
      unawaited(Logger.instance.logException('AppHuiCycle.getCycleByIdInternal', e));
      return null;
    }
  }

  Future<MResponse> listCycles() async {
    try {
      final list = await DBHuiCycle.instance.fetchAll();
      final cycles = list.map(MHuiCycle.fromMap).toList();
      return MResponse(
        message: 'Lấy danh sách chu kỳ thành công!',
        data: cycles.map((e) => e.toMapResponse()).toList(),
      );
    } catch (e) {
      unawaited(Logger.instance.logException('AppHuiCycle.listCycles', e));
      return MResponse(success: false, message: 'Lỗi lấy danh sách chu kỳ: $e');
    }
  }

  Future<List<MHuiCycle>> fetchCyclesInternal() async {
    try {
      final cycles = await DBHuiCycle.instance.fetchAll();
      return cycles.map(MHuiCycle.fromMap).toList();
    } catch (e) {
      unawaited(
          Logger.instance.logException('AppHuiCycle.fetchByIdsInternal', e));
      return [];
    }
  }

  Future<MResponse> createCycle({
    required String name,
    required String type,
    required int value,
  }) async {
    try {
      if (name.isEmpty || value <= 0) {
        return MResponse(
            success: false,
            message: 'Vui lòng nhập đầy đủ thông tin chu kỳ hợp lệ!');
      }

      final cycle = MHuiCycle(
        id: 0,
        name: name,
        type: type,
        value: value,
      );

      final newId = await DBHuiCycle.instance.create(cycle);
      if (newId <= 0) {
        return MResponse(success: false, message: 'Tạo chu kỳ thất bại!');
      }

      final createdCycle = MHuiCycle(
        id: newId,
        name: name,
        type: type,
        value: value,
      );

      return MResponse(
        success: true,
        message: 'Khởi tạo chu kỳ thành công!',
        data: createdCycle.toMapResponse(),
      );
    } catch (e) {
      unawaited(Logger.instance.logException('AppHuiCycle.createCycle', e));
      return MResponse(success: false, message: 'Lỗi tạo chu kỳ: $e');
    }
  }

  Future<MResponse> updateCycle({
    required int id,
    String? name,
    String? type,
    int? value,
  }) async {
    try {
      final cycle = await DBHuiCycle.instance.fetchById(id);
      if (cycle == null) {
        return MResponse(success: false, message: 'Chu kỳ không tồn tại!');
      }

      final updateData = <String, dynamic>{};
      if (name != null && name.isNotEmpty) updateData['name'] = name;
      if (type != null && type.isNotEmpty) updateData['type'] = type;
      if (value != null && value > 0) updateData['value'] = value;

      if (updateData.isEmpty) {
        return MResponse(
            success: false, message: 'Không có dữ liệu nào thay đổi!');
      }

      final success = await DBHuiCycle.instance.update(id, updateData);
      if (!success) {
        return MResponse(success: false, message: 'Cập nhật chu kỳ thất bại!');
      }

      return MResponse(
        success: true,
        message: 'Cập nhật chu kỳ thành công!',
        data: updateData,
      );
    } catch (e) {
      unawaited(Logger.instance.logException('AppHuiCycle.updateCycle', e));
      return MResponse(success: false, message: 'Lỗi cập nhật chu kỳ: $e');
    }
  }

  Future<MResponse> deleteCycle(int id) async {
    try {
      final cycle = await DBHuiCycle.instance.fetchById(id);
      if (cycle == null) {
        return MResponse(success: false, message: 'Chu kỳ không tồn tại!');
      }

      // Should check if any hui is using this cycle before deleting
      final success = await DBHuiCycle.instance.delete(id);
      if (!success) {
        return MResponse(success: false, message: 'Xóa chu kỳ thất bại!');
      }

      return MResponse(success: true, message: 'Xóa chu kỳ thành công!');
    } catch (e) {
      unawaited(Logger.instance.logException('AppHuiCycle.deleteCycle', e));
      return MResponse(success: false, message: 'Lỗi xóa chu kỳ: $e');
    }
  }
}
