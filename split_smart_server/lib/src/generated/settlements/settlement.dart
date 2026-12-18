/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

abstract class Settlement
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  Settlement._({
    this.id,
    required this.groupId,
    required this.fromMember,
    required this.toMember,
    required this.amount,
    String? status,
    this.utrNote,
    DateTime? createdAt,
  }) : status = status ?? 'pending',
       createdAt = createdAt ?? DateTime.now();

  factory Settlement({
    int? id,
    required int groupId,
    required String fromMember,
    required String toMember,
    required double amount,
    String? status,
    String? utrNote,
    DateTime? createdAt,
  }) = _SettlementImpl;

  factory Settlement.fromJson(Map<String, dynamic> jsonSerialization) {
    return Settlement(
      id: jsonSerialization['id'] as int?,
      groupId: jsonSerialization['groupId'] as int,
      fromMember: jsonSerialization['fromMember'] as String,
      toMember: jsonSerialization['toMember'] as String,
      amount: (jsonSerialization['amount'] as num).toDouble(),
      status: jsonSerialization['status'] as String?,
      utrNote: jsonSerialization['utrNote'] as String?,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = SettlementTable();

  static const db = SettlementRepository._();

  @override
  int? id;

  int groupId;

  String fromMember;

  String toMember;

  double amount;

  String status;

  String? utrNote;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [Settlement]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  Settlement copyWith({
    int? id,
    int? groupId,
    String? fromMember,
    String? toMember,
    double? amount,
    String? status,
    String? utrNote,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Settlement',
      if (id != null) 'id': id,
      'groupId': groupId,
      'fromMember': fromMember,
      'toMember': toMember,
      'amount': amount,
      'status': status,
      if (utrNote != null) 'utrNote': utrNote,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Settlement',
      if (id != null) 'id': id,
      'groupId': groupId,
      'fromMember': fromMember,
      'toMember': toMember,
      'amount': amount,
      'status': status,
      if (utrNote != null) 'utrNote': utrNote,
      'createdAt': createdAt.toJson(),
    };
  }

  static SettlementInclude include() {
    return SettlementInclude._();
  }

  static SettlementIncludeList includeList({
    _is.WhereExpressionBuilder<SettlementTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SettlementTable>? orderBy,
    _is.OrderByListBuilder<SettlementTable>? orderByList,
    SettlementInclude? include,
  }) {
    return SettlementIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _SettlementImpl extends Settlement {
  _SettlementImpl({
    int? id,
    required int groupId,
    required String fromMember,
    required String toMember,
    required double amount,
    String? status,
    String? utrNote,
    DateTime? createdAt,
  }) : super._(
         id: id,
         groupId: groupId,
         fromMember: fromMember,
         toMember: toMember,
         amount: amount,
         status: status,
         utrNote: utrNote,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [Settlement]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  Settlement copyWith({
    Object? id = _Undefined,
    int? groupId,
    String? fromMember,
    String? toMember,
    double? amount,
    String? status,
    Object? utrNote = _Undefined,
    DateTime? createdAt,
  }) {
    return Settlement(
      id: id is int? ? id : this.id,
      groupId: groupId ?? this.groupId,
      fromMember: fromMember ?? this.fromMember,
      toMember: toMember ?? this.toMember,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      utrNote: utrNote is String? ? utrNote : this.utrNote,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class SettlementUpdateTable extends _is.UpdateTable<SettlementTable> {
  SettlementUpdateTable(super.table);

  _is.ColumnValue<int, int> groupId(int value) => _is.ColumnValue(
    table.groupId,
    value,
  );

  _is.ColumnValue<String, String> fromMember(String value) => _is.ColumnValue(
    table.fromMember,
    value,
  );

  _is.ColumnValue<String, String> toMember(String value) => _is.ColumnValue(
    table.toMember,
    value,
  );

  _is.ColumnValue<double, double> amount(double value) => _is.ColumnValue(
    table.amount,
    value,
  );

  _is.ColumnValue<String, String> status(String value) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<String, String> utrNote(String? value) => _is.ColumnValue(
    table.utrNote,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class SettlementTable extends _is.Table<int?> {
  SettlementTable({super.tableRelation}) : super(tableName: 'settlement') {
    updateTable = SettlementUpdateTable(this);
    groupId = _is.ColumnInt(
      'groupId',
      this,
    );
    fromMember = _is.ColumnString(
      'fromMember',
      this,
    );
    toMember = _is.ColumnString(
      'toMember',
      this,
    );
    amount = _is.ColumnDouble(
      'amount',
      this,
    );
    status = _is.ColumnString(
      'status',
      this,
      hasDefault: true,
    );
    utrNote = _is.ColumnString(
      'utrNote',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final SettlementUpdateTable updateTable;

  late final _is.ColumnInt groupId;

  late final _is.ColumnString fromMember;

  late final _is.ColumnString toMember;

  late final _is.ColumnDouble amount;

  late final _is.ColumnString status;

  late final _is.ColumnString utrNote;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    groupId,
    fromMember,
    toMember,
    amount,
    status,
    utrNote,
    createdAt,
  ];
}

class SettlementInclude extends _is.IncludeObject {
  SettlementInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => Settlement.t;
}

class SettlementIncludeList extends _is.IncludeList {
  SettlementIncludeList._({
    _is.WhereExpressionBuilder<SettlementTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Settlement.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => Settlement.t;
}

class SettlementRepository {
  const SettlementRepository._();

  /// Returns a list of [Settlement]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<Settlement>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SettlementTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SettlementTable>? orderBy,
    _is.OrderByListBuilder<SettlementTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<Settlement>(
      where: where?.call(Settlement.t),
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [Settlement]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `Settlement.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<Settlement>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SettlementTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SettlementTable>? orderBy,
    _is.OrderByListBuilder<SettlementTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<Settlement>(
      where: where?.call(Settlement.t),
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [Settlement] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<Settlement?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SettlementTable>? where,
    int? offset,
    _is.OrderByBuilder<SettlementTable>? orderBy,
    _is.OrderByListBuilder<SettlementTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<Settlement>(
      where: where?.call(Settlement.t),
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [Settlement] by its [id] or null if no such row exists.
  Future<Settlement?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<Settlement>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [Settlement]s in the list and returns the inserted rows.
  ///
  /// The returned [Settlement]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Settlement>> insert(
    _is.DatabaseSession session,
    List<Settlement> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<Settlement>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [Settlement] and returns the inserted row.
  ///
  /// The returned [Settlement] will have its `id` field set.
  Future<Settlement> insertRow(
    _is.DatabaseSession session,
    Settlement row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<Settlement>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [Settlement]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [Settlement]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Settlement>> upsert(
    _is.DatabaseSession session,
    List<Settlement> rows, {
    required _is.ColumnSelections<SettlementTable> conflictColumns,
    _is.ColumnSelections<SettlementTable>? updateColumns,
    _is.WhereExpressionBuilder<SettlementTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<Settlement>(
      rows,
      conflictColumns: conflictColumns(Settlement.t),
      updateColumns: updateColumns?.call(Settlement.t),
      updateWhere: updateWhere?.call(Settlement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [Settlement] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [Settlement] will have its `id` field set.
  Future<Settlement?> upsertRow(
    _is.DatabaseSession session,
    Settlement row, {
    required _is.ColumnSelections<SettlementTable> conflictColumns,
    _is.ColumnSelections<SettlementTable>? updateColumns,
    _is.WhereExpressionBuilder<SettlementTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<Settlement>(
      row,
      conflictColumns: conflictColumns(Settlement.t),
      updateColumns: updateColumns?.call(Settlement.t),
      updateWhere: updateWhere?.call(Settlement.t),
      transaction: transaction,
    );
  }

  /// Updates all [Settlement]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Settlement>> update(
    _is.DatabaseSession session,
    List<Settlement> rows, {
    _is.ColumnSelections<SettlementTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<Settlement>(
      rows,
      columns: columns?.call(Settlement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [Settlement]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Settlement> updateRow(
    _is.DatabaseSession session,
    Settlement row, {
    _is.ColumnSelections<SettlementTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<Settlement>(
      row,
      columns: columns?.call(Settlement.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Settlement] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Settlement?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SettlementUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<Settlement>(
      id,
      columnValues: columnValues(Settlement.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Settlement]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Settlement>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SettlementUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SettlementTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SettlementTable>? orderBy,
    _is.OrderByListBuilder<SettlementTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<Settlement>(
      columnValues: columnValues(Settlement.t.updateTable),
      where: where(Settlement.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [Settlement]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Settlement>> delete(
    _is.DatabaseSession session,
    List<Settlement> rows, {
    _is.OrderByBuilder<SettlementTable>? orderBy,
    _is.OrderByListBuilder<SettlementTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<Settlement>(
      rows,
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [Settlement].
  Future<Settlement> deleteRow(
    _is.DatabaseSession session,
    Settlement row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Settlement>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<Settlement>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SettlementTable> where,
    _is.OrderByBuilder<SettlementTable>? orderBy,
    _is.OrderByListBuilder<SettlementTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<Settlement>(
      where: where(Settlement.t),
      orderBy: orderBy?.call(Settlement.t),
      orderByList: orderByList?.call(Settlement.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SettlementTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<Settlement>(
      where: where?.call(Settlement.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [Settlement] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SettlementTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<Settlement>(
      where: where(Settlement.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
