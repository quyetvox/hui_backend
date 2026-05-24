import 'package:hui_backend/domain/core/configs/env.dart';
import 'package:mysql_client/mysql_client.dart';

class MySQLClient {
  factory MySQLClient() {
    _instance ??= MySQLClient._();
    return _instance!;
  }
  static MySQLClient? _instance;
  
  MySQLConnectionPool? _pool;

  MySQLClient._();

  /// Khởi tạo Pool kết nối. Nếu đã tồn tại thì bỏ qua.
  void initialize() {
    if (_pool != null) return;
    
    _pool = MySQLConnectionPool(
      host: DB_HOST,
      port: DB_PORT,
      userName: DB_USERNAME,
      password: DB_PASSWORD,
      databaseName: DB_NAME,
      maxConnections: 10, // Số lượng kết nối tối đa trong pool
    );
  }

  /// Trả về Pool kết nối (pool này có thể gọi .execute trực tiếp)
  Future<MySQLConnectionPool> getConnection() async {
    initialize();
    return _pool!;
  }

  Future<bool> isConnected() async {
    return _pool != null;
  }

  Future<void> close() async {
    if (_pool != null) {
      await _pool!.close();
      _pool = null;
    }
  }

  /// Thực thi transaction sử dụng cơ chế của Pool
  Future<T> executeNativeTransaction<T>(
    Future<T> Function(MySQLConnection) operation,
  ) async {
    initialize();
    try {
      return await _pool!.transactional((txn) => operation(txn));
    } catch (e) {
      throw DatabaseException('Transaction failed: $e');
    }
  }
}

class DatabaseException implements Exception {
  final String message;

  DatabaseException(this.message);

  @override
  String toString() => 'DatabaseException: $message';
}
