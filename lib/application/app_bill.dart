import 'dart:async';
import 'package:hui_backend/application/app_hui.dart';
import 'package:hui_backend/application/app_hui_user.dart';
import 'package:hui_backend/application/app_term.dart';
import 'package:hui_backend/domain/core/network/response_mode.dart';
import 'package:hui_backend/domain/models/bill/bill_res_model.dart';
import 'package:hui_backend/domain/models/bill/user_term_bill_model.dart';
import 'package:hui_backend/domain/models/transaction/payment_transaction_model.dart';
import 'package:hui_backend/domain/tools/extention_helper.dart';
import 'package:hui_backend/domain/tools/logger.dart';
import 'package:hui_backend/infrastructure/core/database/query_builder_v2.dart';
import 'package:hui_backend/infrastructure/database/db_bill.dart';
import 'package:hui_backend/infrastructure/database/db_hui.dart';
import 'package:hui_backend/infrastructure/database/db_hui_term.dart';
import 'package:hui_backend/infrastructure/database/db_hui_user.dart';
import 'package:hui_backend/infrastructure/database/db_payment_transaction.dart';

class AppBill {
  AppBill._();
  static final AppBill instance = AppBill._();

  Future<MResponse> fetchUserBills(int userId) async {
    try {
      final res = await DBBill.instance.fetchByUserId(userId);
      final bills = res.map(MBillTermRes.fromMap).toList();
      return MResponse(
        message: 'Lấy hóa đơn thành công!',
        data: bills.map((e) => e.toMapResponse()).toList(),
      );
    } catch (e) {
      unawaited(Logger.instance.logException('AppBill.fetchUserBills', e));
      return MResponse(success: false, message: 'Lỗi lấy hóa đơn: $e');
    }
  }

  Future<MResponse> fetchHuiBills(int huiId) async {
    try {
      final res = await DBBill.instance.fetchByHuiId(huiId);
      final bills = res.map(MBillTermRes.fromMap).toList();
      return MResponse(
        message: 'Lấy hóa đơn thành công!',
        data: bills.map((e) => e.toMapResponse()).toList(),
      );
    } catch (e) {
      unawaited(Logger.instance.logException('AppBill.fetchUserBills', e));
      return MResponse(success: false, message: 'Lỗi lấy hóa đơn: $e');
    }
  }

  Future<MResponse> settleTerm(
      int userId, String id, Map<String, dynamic> body) async {
    try {
      final huiId = id.stringToInt();
      final termNumber = body['term_number'].toString().stringToInt();
      final winnerUserId = body['winner_user_id'].toString().stringToInt();
      final bidAmount = body['bid_amount'].toString().stringToNum;

      if (huiId <= 0 ||
          termNumber <= 0 ||
          winnerUserId <= 0 ||
          bidAmount < 0) {
        return MResponse(success: false, message: 'Thông tin không hợp lệ!');
      }

      final hui = await AppHui.instance.fetchByIdInternal(huiId);
      if (hui == null) {
        return MResponse(success: false, message: 'Dây hụi không tồn tại!');
      }

      final terms = await AppTerm.instance.listTermsByHuiIdInternal(huiId);
      final term = terms.firstWhereOrNull((t) => t.termNumber == termNumber);
      if (term == null) {
        return MResponse(success: false, message: 'Kỳ hụi không tồn tại!');
      }

      if (term.status == 2) {
        return MResponse(
            success: false, message: 'Kỳ hụi này đã được đấu hốt hụi rồi!');
      }

      final huiUsers = await AppHuiUser.instance.listByHuiId(huiId);
      final winnerHuiUser =
          huiUsers.firstWhereOrNull((u) => u.userId == winnerUserId);
      if (winnerHuiUser == null) {
        return MResponse(
            success: false,
            message: 'Thành viên hốt hụi không thuộc dây hụi này!');
      }

      if (winnerHuiUser.isWithdrawn == 1) {
        return MResponse(
            success: false,
            message: 'Thành viên này đã hốt hụi ở kỳ trước rồi!');
      }

      final success = await QueryBuilder.transaction<bool>((conn) async {
        // 1. Mark term as closed with the winner info
        await DBHuiTerm.instance.closeTerm(
            term.id, term.toMapCloseTerm(winnerHuiUser.id, bidAmount),
            connection: conn);

        // 2. Mark member as withdrawn
        await DBHuiUser.instance.markAsWithdrawn(
            winnerHuiUser.id, winnerHuiUser.toMapMarkAsWithdrawn(term.id),
            connection: conn);

        if (termNumber == hui.memberIds.length) {
          await DBHui.instance.updateStatus(hui.id, 3, connection: conn);
        }

        final listBills = <Map<String, dynamic>>[];

        for (final member in huiUsers) {
          if (member.id == winnerHuiUser.id) {
            //nhận tiền từ chủ hụi
            final expectedAmount = hui.priceBefore * (hui.memberIds.length - 1);
            final totalBidAmount =
                bidAmount * (hui.memberIds.length - termNumber);
            final remainingAmount =
                expectedAmount - totalBidAmount - hui.commissionAmount;
            listBills.add(MUserTermBill(
              huiTermId: term.id,
              huiUserId: member.id,
              expectedAmount: expectedAmount,
              totalBidAmount: totalBidAmount,
              remainingAmount: remainingAmount,
              type: 0,
              createdBy: userId,
            ).toMapCreate());
          } else {
            //đóng tiền cho chủ hụi
            if (member.isWithdrawn == 1) {
              //đã hốt hụi ở kỳ trước
              final expectedAmount = hui.priceAfter;
              listBills.add(MUserTermBill(
                huiTermId: term.id,
                huiUserId: member.id,
                expectedAmount: expectedAmount,
                remainingAmount: expectedAmount,
                createdBy: userId,
              ).toMapCreate());
            } else {
              final expectedAmount = hui.priceBefore;
              listBills.add(MUserTermBill(
                huiTermId: term.id,
                huiUserId: member.id,
                expectedAmount: expectedAmount,
                remainingAmount: expectedAmount - bidAmount,
                createdBy: userId,
              ).toMapCreate());
            }
          }
        }

        final result =
            await DBBill.instance.createMany(listBills, connection: conn);
        if (!result) {
          throw Exception('AppBill.settleTerm: failed to create bills');
        }
        return true;
      });

      if (!success) {
        return MResponse(
            success: false, message: 'Xử lý đấu hốt hụi thất bại!');
      }

      return MResponse(message: 'Đấu hốt hụi thành công!');
    } catch (e) {
      unawaited(Logger.instance.logException('AppBill.settleTerm', e));
      return MResponse(success: false, message: 'Lỗi xử lý đấu hốt hụi: $e');
    }
  }

  Future<MResponse> payBill({
    required int billId,
    required int amount,
    String? note,
  }) async {
    try {
      if (amount <= 0) {
        return MResponse(
            success: false, message: 'Số tiền đóng hụi phải lớn hơn 0!');
      }

      final billData = await DBBill.instance.fetchById(billId);
      if (billData == null) {
        return MResponse(
            success: false, message: 'Hóa đơn đóng hụi không tồn tại!');
      }

      final expected =
          int.tryParse(billData['expected_amount']?.toString() ?? '0') ?? 0;
      final penalty =
          int.tryParse(billData['penalty_amount']?.toString() ?? '0') ?? 0;
      final paid =
          int.tryParse(billData['remaining_amount']?.toString() ?? '0') ?? 0;

      final totalDue = expected + penalty;
      final remaining = totalDue - paid;

      if (amount > remaining) {
        return MResponse(
          success: false,
          message:
              'Số tiền đóng vượt quá dư nợ còn lại (Tối đa: $remaining đ)!',
        );
      }

      final success = await QueryBuilder.transaction<bool>((conn) async {
        final newPaid = paid + amount;
        final status = newPaid >= totalDue ? 3 : 2; // 3: paid, 2: partial

        // 1. Update bill progress
        await DBBill.instance.updatePaymentProgress(
            billId, newPaid, penalty, status,
            connection: conn);

        // 2. Insert ledger payment transaction
        final txn = MPaymentTransaction(
          id: 0,
          userTermBillId: billId,
          amount: amount,
          type: 'payment',
          note: note ?? 'Đóng tiền hụi kỳ',
        );
        final txnId =
            await DBPaymentTransaction.instance.create(txn, connection: conn);
        if (txnId <= 0) {
          throw Exception(
              'AppBill.payBill: failed to insert payment transaction');
        }

        return true;
      });

      if (!success) {
        return MResponse(success: false, message: 'Đóng tiền hụi thất bại!');
      }

      return MResponse(success: true, message: 'Đóng tiền hụi thành công!');
    } catch (e) {
      unawaited(Logger.instance.logException('AppBill.payBill', e));
      return MResponse(success: false, message: 'Lỗi đóng tiền hụi: $e');
    }
  }

  Future<MResponse> runCronjobPenalty() async {
    try {
      final overdueBills = await DBBill.instance.fetchUnpaidOverdueBills();
      var penaltiesCount = 0;

      await QueryBuilder.transaction<void>((conn) async {
        for (final bill in overdueBills) {
          final lateFeeType =
              int.tryParse(bill['late_fee_type']?.toString() ?? '1') ?? 1;
          final lateFeeAmount =
              int.tryParse(bill['late_fee_amount']?.toString() ?? '0') ?? 0;
          final expectedAmount =
              int.tryParse(bill['expected_amount']?.toString() ?? '0') ?? 0;

          if (lateFeeAmount <= 0) continue;

          var newPenalty = 0;
          if (lateFeeType == 1) {
            newPenalty = lateFeeAmount;
          } else if (lateFeeType == 2) {
            newPenalty = (expectedAmount * lateFeeAmount / 100).round();
          }

          if (newPenalty > 0) {
            await QueryBuilder(DBBill.tableName)
                .useConnection(conn)
                .whereEq('id', int.parse(bill['id'].toString()))
                .update({
              'penalty_amount': newPenalty,
              'status': 4, // 4: late
            }).execute();

            penaltiesCount++;
          }
        }
      });

      return MResponse(
        success: true,
        message:
            'Hoàn thành quét tự động phạt trễ đóng hụi! Cập nhật $penaltiesCount hóa đơn trễ hạn.',
      );
    } catch (e) {
      unawaited(Logger.instance.logException('AppBill.runCronjobPenalty', e));
      return MResponse(
          success: false, message: 'Lỗi chạy phạt trễ đóng hụi: $e');
    }
  }
}
