import 'dart:async';
import 'package:hui_backend/domain/tools/debugging.dart';
import 'package:hui_backend/infrastructure/core/database/mysql_client.dart';
import 'package:mysql_client/mysql_client.dart';

enum JoinType { inner, left, right, full }

// Lớp quản lý một điều kiện join
class JoinCondition {
  final String? onLeft;
  final String? onRight;
  final String operator;
  final String? rawOn;

  JoinCondition({
    this.onLeft,
    this.onRight,
    this.operator = '=',
    this.rawOn,
  });
}

class _JoinCondition {
  final JoinType type;
  final String table;
  final List<JoinCondition>? conditions;
  final String? rawOn; // Hỗ trợ chuỗi ON tùy chỉnh

  _JoinCondition(this.type, this.table, {this.conditions, this.rawOn});
}

class JoinClause {
  final List<_JoinCondition> _joins = [];
  final Map<String, dynamic> _parameters = {};

  void addJoin({
    required String table,
    List<JoinCondition>? conditions,
    String? rawOn,
    JoinType type = JoinType.left,
  }) {
    _joins
        .add(_JoinCondition(type, table, conditions: conditions, rawOn: rawOn));
  }

  void addSubqueryJoin({
    required QueryBuilder subquery,
    required String alias,
    required List<JoinCondition> conditions,
    JoinType type = JoinType.left,
  }) {
    final subqueryString = '(${subquery.build()}) AS $alias';
    _joins.add(_JoinCondition(type, subqueryString, conditions: conditions));
    _parameters.addAll(subquery.params);
  }

  void addFindInSetJoin({
    required String table,
    required String onLeft,
    required String onRight,
    JoinType type = JoinType.left,
  }) {
    addJoin(
      table: table,
      conditions: [
        JoinCondition(onLeft: onLeft, onRight: onRight, operator: 'FIND_IN_SET')
      ],
      type: type,
    );
  }

  String buildJoinClause() {
    if (_joins.isEmpty) return '';

    final joinParts = <String>[];
    for (final join in _joins) {
      final joinType = _getJoinTypeString(join.type);

      var conditionStr = '';
      if (join.rawOn != null) {
        conditionStr = join.rawOn!;
      } else if (join.conditions != null) {
        conditionStr = join.conditions!.map((condition) {
          if (condition.rawOn != null) {
            return condition.rawOn!;
          }
          if (condition.operator == 'FIND_IN_SET') {
            return 'FIND_IN_SET(${condition.onLeft}, ${condition.onRight})';
          }
          return '${condition.onLeft} ${condition.operator} ${condition.onRight}';
        }).join(' AND ');
      }

      joinParts.add('$joinType ${join.table} ON $conditionStr');
    }
    return ' ${joinParts.join(' ')}';
  }

  String _getJoinTypeString(JoinType type) {
    switch (type) {
      case JoinType.inner:
        return 'INNER JOIN';
      case JoinType.left:
        return 'LEFT JOIN';
      case JoinType.right:
        return 'RIGHT JOIN';
      case JoinType.full:
        return 'FULL JOIN';
    }
  }

  Map<String, dynamic> getParameters() => _parameters;
}

class Condition {
  final String field;
  final String operator;
  final String value;
  Condition(this.field, this.operator, this.value);
}

class WhereClause {
  static int _globalCounter = 0;
  final List<Condition> _andConditions = [];
  final List<Condition> _orConditions = [];
  final Map<String, dynamic> _parameters = {};
  final List<BetweenCondition> _betweenConditions = [];
  final List<String> _rawConditions = [];

  String _generateParamName(String field) {
    return '${field.replaceAll('.', '_').replaceAll(RegExp('[^a-zA-Z0-9_]'), '')}_${_globalCounter++}';
  }

  void addCondition(String field, {dynamic fieldValue, String operator = '='}) {
    final paramName = _generateParamName(field);
    _parameters[paramName] = fieldValue ?? field;
    _andConditions.add(Condition(field, operator, paramName));
  }

  void addOrConditions(String field,
      {dynamic fieldValue, String operator = '='}) {
    final paramName = _generateParamName(field);
    _parameters[paramName] = fieldValue ?? field;
    _orConditions.add(Condition(field, operator, paramName));
  }

  void addInCondition(String field, List<dynamic> values) {
    if (values.isEmpty) return;
    final paramNames = <String>[];
    for (final value in values) {
      final pName = _generateParamName(field);
      _parameters[pName] = value;
      paramNames.add(':$pName');
    }
    _andConditions.add(Condition(field, 'IN', '(${paramNames.join(', ')})'));
  }

  void addBetweenCondition(String field, dynamic minValue, dynamic maxValue) {
    final minParam = _generateParamName('${field}_min');
    final maxParam = _generateParamName('${field}_max');
    _parameters[minParam] = minValue;
    _parameters[maxParam] = maxValue;
    _betweenConditions.add(BetweenCondition(field, minParam, maxParam));
  }

  void addRawCondition(String rawCondition) {
    if (rawCondition.trim().isNotEmpty) {
      _rawConditions.add(rawCondition);
    }
  }

  String buildWhereClause() {
    final whereParts = <String>[];

    for (final condition in _andConditions) {
      if (condition.operator.toUpperCase() == 'IN') {
        whereParts.add('${condition.field} IN ${condition.value}');
      } else if (condition.operator.toUpperCase() == 'MATCH') {
        whereParts
            .add('MATCH(${condition.field}) AGAINST(:${condition.value})');
      } else {
        whereParts.add(
            '${condition.field} ${condition.operator} :${condition.value}');
      }
    }

    if (_orConditions.isNotEmpty) {
      final orParts = _orConditions
          .map((c) => '${c.field} ${c.operator} :${c.value}')
          .join(' OR ');
      whereParts.add('($orParts)');
    }

    for (final b in _betweenConditions) {
      whereParts.add('${b.field} BETWEEN :${b.minParam} AND :${b.maxParam}');
    }

    whereParts.addAll(_rawConditions);

    return whereParts.isEmpty ? '' : ' WHERE ${whereParts.join(' AND ')}';
  }

  Map<String, dynamic> getParameters() => _parameters;
}

class BetweenCondition {
  final String field;
  final String minParam;
  final String maxParam;
  BetweenCondition(this.field, this.minParam, this.maxParam);
}

class PaginatedResult<T> {
  final List<T> data;
  final int total;
  final int currentPage;
  final int perPage;
  final int lastPage;

  PaginatedResult({
    required this.data,
    required this.total,
    required this.currentPage,
    required this.perPage,
  }) : lastPage = (total / perPage).ceil();

  Map<String, dynamic> toJson() => {
        'data': data,
        'total': total,
        'current_page': currentPage,
        'per_page': perPage,
        'last_page': lastPage,
      };
}

class QueryBuilder {
  final dynamic _table;
  String tableAlias = '';
  WhereClause? _whereClause;
  JoinClause? _joinClause;
  final List<String> _columns = [];
  final Map<String, dynamic> _values = {};
  final Map<String, String> _expressions = {};
  List<Map<String, dynamic>> _batchValues = [];
  Map<String, List<Map<String, String>>> _whenConditions = {};
  String? _orderBy;
  String? _groupBy;
  int? _start;
  int? _limit;
  String? _sqlType;

  dynamic _activeConnection;
  final Map<String, dynamic> _buildParams = {};

  // Getter để truy cập tham số (dùng cho test/debug)
  Map<String, dynamic> get params => _buildParams;

  QueryBuilder(this._table, {this.tableAlias = ''});

  // Transaction Support
  static Future<T> transaction<T>(
      Future<T> Function(MySQLConnection txn) callback) async {
    final mysqlClient = MySQLClient();
    final conn = await mysqlClient.getConnection();
    try {
      final result =
          await conn.transactional((MySQLConnection txn) => callback(txn));
      return result as T;
    } catch (e) {
      StackTrack.printError('Transaction Failed: $e');
      throw DatabaseException('Transaction failed: $e');
    }
  }

  QueryBuilder useConnection(dynamic conn) {
    _activeConnection = conn;
    return this;
  }

  // Fluent Methods
  QueryBuilder select(List<String> columns) {
    _sqlType = 'SELECT';
    _columns.addAll(columns);
    return this;
  }

  WhereClause _ensureWhere() => _whereClause ??= WhereClause();
  JoinClause _ensureJoin() => _joinClause ??= JoinClause();

  // Shorthand WHERE with 'when'
  QueryBuilder where(String field, String operator, dynamic value,
      {bool when = true}) {
    if (when) {
      _ensureWhere().addCondition(field, fieldValue: value, operator: operator);
    }
    return this;
  }

  QueryBuilder whereEq(String field, dynamic value, {bool when = true}) {
    if (when) _ensureWhere().addCondition(field, fieldValue: value);
    return this;
  }

  QueryBuilder whereOrEq(String field, dynamic value, {bool when = true}) {
    if (when) _ensureWhere().addOrConditions(field, fieldValue: value);
    return this;
  }

  QueryBuilder whereNotEq(String field, dynamic value, {bool when = true}) {
    if (when) {
      _ensureWhere().addCondition(field, fieldValue: value, operator: '!=');
    }
    return this;
  }

  QueryBuilder whereIfNotEmpty(String field, dynamic value) {
    final bool isNotEmpty = value != null && value.toString().trim().isNotEmpty;
    return whereEq(field, value, when: isNotEmpty);
  }

  QueryBuilder whereIn(String field, List<dynamic> values, {bool when = true}) {
    if (when && values.isNotEmpty) _ensureWhere().addInCondition(field, values);
    return this;
  }

  QueryBuilder whereLike(String field, String pattern, {bool when = true}) {
    if (when) {
      _ensureWhere().addCondition(field, fieldValue: pattern, operator: 'LIKE');
    }
    return this;
  }

  QueryBuilder whereOrLike(String field, String pattern, {bool when = true}) {
    if (when) {
      _ensureWhere()
          .addOrConditions(field, fieldValue: pattern, operator: 'LIKE');
    }
    return this;
  }

  QueryBuilder whereBetween(String field, dynamic min, dynamic max,
      {bool when = true}) {
    if (when) _ensureWhere().addBetweenCondition(field, min, max);
    return this;
  }

  QueryBuilder whereRaw(String raw, {bool when = true}) {
    if (when) _ensureWhere().addRawCondition(raw);
    return this;
  }

  // Shorthand JOIN with 'when'
  QueryBuilder join(String table, String on,
      {bool when = true, JoinType type = JoinType.left}) {
    if (when) _ensureJoin().addJoin(table: table, rawOn: on, type: type);
    return this;
  }

  QueryBuilder joinFindInSet(String table, String onLeft, String onRight,
      {bool when = true, JoinType type = JoinType.left}) {
    if (when) {
      _ensureJoin().addFindInSetJoin(
        table: table,
        onLeft: onLeft,
        onRight: onRight,
        type: type,
      );
    }
    return this;
  }

  QueryBuilder joinSubQuery({
    required QueryBuilder subquery,
    required String alias,
    required String on,
    bool when = true,
    JoinType type = JoinType.left,
  }) {
    if (when) {
      _ensureJoin().addSubqueryJoin(
        subquery: subquery,
        alias: alias,
        conditions: [JoinCondition(rawOn: on)],
        type: type,
      );
    }
    return this;
  }

  QueryBuilder groupBy(String columns) {
    _groupBy = columns;
    return this;
  }

  QueryBuilder orderBy(String columns, {bool ascending = true}) {
    _orderBy = '$columns ${ascending ? 'ASC' : 'DESC'}';
    return this;
  }

  QueryBuilder limit(int count, {int start = 0}) {
    _limit = count;
    _start = start;
    return this;
  }

  // Write Operations
  QueryBuilder insert(Map<String, dynamic> values) {
    _sqlType = 'INSERT';
    _values.addAll(values);
    return this;
  }

  QueryBuilder insertMany(List<Map<String, dynamic>> values) {
    if (values.isEmpty) throw Exception('No values provided for insertMany');
    _sqlType = 'INSERT_MANY';
    _batchValues = values;
    return this;
  }

  QueryBuilder update(
    Map<String, dynamic> values, {
    Map<String, String>? expressions,
    Map<String, List<Map<String, String>>>? whenConditions,
  }) {
    _sqlType = 'UPDATE';
    _values.addAll(values);
    if (expressions != null) _expressions.addAll(expressions);
    if (whenConditions != null) _whenConditions = whenConditions;
    return this;
  }

  QueryBuilder delete() {
    _sqlType = 'DELETE';
    return this;
  }

  // Core Build Logic
  String build() {
    _buildParams.clear();
    if (_whereClause != null) {
      _buildParams.addAll(_whereClause!.getParameters());
    }
    if (_joinClause != null) _buildParams.addAll(_joinClause!.getParameters());

    if (_sqlType == 'INSERT' || _sqlType == 'UPDATE') {
      _values.forEach((key, value) {
        final paramKey = key.replaceAll('.', '_');
        _buildParams[paramKey] = value;
      });
    }

    if (_sqlType == 'INSERT_MANY') {
      for (var i = 0; i < _batchValues.length; i++) {
        final record = _batchValues[i];
        record.forEach((key, value) {
          final paramKey = '${key.replaceAll('.', '_')}_$i';
          _buildParams[paramKey] = value;
        });
      }
    }

    switch (_sqlType) {
      case 'SELECT':
        return _buildSelect();
      case 'INSERT':
        return _buildInsert();
      case 'INSERT_MANY':
        return _buildInsertMany();
      case 'UPDATE':
        return _buildUpdate();
      case 'DELETE':
        return _buildDelete();
      default:
        throw Exception('SQL type not set');
    }
  }

  String toSql() {
    var query = build();
    final sortedKeys = _buildParams.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final key in sortedKeys) {
      final val = _buildParams[key];
      final valStr = val is String
          ? "'${val.replaceAll("'", "''")}'"
          : (val?.toString() ?? 'NULL');
      query = query.replaceAll(':$key', valStr);
    }
    return query;
  }

  String _buildSelect() {
    final table =
        _table is QueryBuilder ? '(${_table.build()}) AS $tableAlias' : _table;
    final cols = _columns.isEmpty ? '*' : _columns.join(', ');
    var sql = 'SELECT $cols FROM $table';
    if (_joinClause != null) sql += _joinClause!.buildJoinClause();
    if (_whereClause != null) sql += _whereClause!.buildWhereClause();
    if (_groupBy != null) sql += ' GROUP BY $_groupBy';
    if (_orderBy != null) sql += ' ORDER BY $_orderBy';
    if (_limit != null) sql += ' LIMIT $_start, $_limit';
    return sql;
  }

  String _buildInsert() {
    final cols = _values.keys.join(', ');
    final placeholders =
        _values.keys.map((k) => ':${k.replaceAll('.', '_')}').join(', ');
    return 'INSERT INTO $_table ($cols) VALUES ($placeholders)';
  }

  String _buildInsertMany() {
    final firstRecord = _batchValues.first;
    final cols = firstRecord.keys.join(', ');
    final allPlaceholders = <String>[];

    for (var i = 0; i < _batchValues.length; i++) {
      final record = _batchValues[i];
      final rowPlaceholders =
          record.keys.map((k) => ':${k.replaceAll('.', '_')}_$i').join(', ');
      allPlaceholders.add('($rowPlaceholders)');
    }

    return 'INSERT INTO $_table ($cols) VALUES ${allPlaceholders.join(', ')}';
  }

  String _buildUpdate() {
    final setClauses = <String>[];

    // Static values
    _values.forEach((key, value) {
      setClauses.add('$key = :${key.replaceAll('.', '_')}');
    });

    // Expressions (e.g. count = count + 1)
    _expressions.forEach((key, expression) {
      setClauses.add('$key = $expression');
    });

    // CASE WHEN conditions
    _whenConditions.forEach((column, conditions) {
      final caseParts = <String>['CASE'];
      for (final cond in conditions) {
        if (cond.containsKey('condition') && cond.containsKey('value')) {
          caseParts.add('WHEN ${cond['condition']} THEN ${cond['value']}');
        } else if (cond.containsKey('default')) {
          caseParts.add('ELSE ${cond['default']}');
        }
      }
      caseParts.add('END');
      setClauses.add('$column = ${caseParts.join(' ')}');
    });

    var sql = 'UPDATE $_table SET ${setClauses.join(', ')}';
    if (_whereClause != null) sql += _whereClause!.buildWhereClause();
    return sql;
  }

  String _buildDelete() {
    var sql = 'DELETE FROM $_table';
    if (_whereClause != null) sql += _whereClause!.buildWhereClause();
    return sql;
  }

  // Execution Methods
  Future<IResultSet> _execute() async {
    final conn = _activeConnection ?? await MySQLClient().getConnection();
    final sql = build();
    try {
      final result = await conn.execute(sql, _buildParams);
      return result as IResultSet;
    } catch (e) {
      StackTrack.printError('SQL Error: ${toSql()}');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> get() async {
    final res = await _execute();
    return res.rows.map((r) => Map<String, dynamic>.from(r.assoc())).toList();
  }

  Future<Map<String, dynamic>?> first() async {
    final res = await _execute();
    if (res.rows.isEmpty) return null;
    return Map<String, dynamic>.from(res.rows.first.assoc());
  }

  Future<int> insertGetId() async {
    final res = await _execute();
    return res.lastInsertID.toInt();
  }

  Future<bool> execute() async {
    final res = await _execute();
    return res.affectedRows.toInt() > 0;
  }

  Future<PaginatedResult<Map<String, dynamic>>> paginate(
      int page, int perPage) async {
    final originalColumns = List<String>.from(_columns);
    final originalLimit = _limit;
    final originalStart = _start;

    try {
      // Count
      _columns.clear();
      _columns.add('COUNT(*) as total');
      _limit = null;
      _start = null;
      final countRow = await first();
      final total = int.tryParse(countRow?['total']?.toString() ?? '0') ?? 0;

      // Data
      _columns.clear();
      _columns.addAll(originalColumns);
      _limit = perPage;
      _start = (page - 1) * perPage;
      final data = await get();

      return PaginatedResult(
          data: data, total: total, currentPage: page, perPage: perPage);
    } finally {
      _columns.clear();
      _columns.addAll(originalColumns);
      _limit = originalLimit;
      _start = originalStart;
    }
  }

  // --- ALIASES FOR BACKWARD COMPATIBILITY ---
  Future<List<Map<String, dynamic>>> executeQueryReturnResults() => get();
  Future<Map<String, dynamic>?> executeQueryReturnResult() => first();
  Future<int> executeQueryReturnLastID() => insertGetId();
  Future<bool> executeQueryReturnStatus() => execute();
  Future<bool> executed(String sql, Map<String, dynamic> params) async {
    final res = await executeRaw(sql, params, conn: _activeConnection);
    return res.affectedRows.toInt() > 0;
  }

  Future<T> executeInTransaction<T>(
          Future<T> Function(MySQLConnection txn) op) =>
      transaction(op);

  static Future<IResultSet> executeRaw(String sql, Map<String, dynamic> params,
      {dynamic conn}) async {
    final connection = conn ?? await MySQLClient().getConnection();
    final result = await connection.execute(sql, params);
    return result as IResultSet;
  }
}
