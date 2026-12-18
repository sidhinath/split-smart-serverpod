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
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'package:split_smart_client/src/protocol/protocol.dart' as _i88t8rgr;

abstract class Expense
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  Expense._({
    this.id,
    required this.groupId,
    required this.groupName,
    required this.title,
    required this.amount,
    required this.paidBy,
    required this.splitAmong,
    required this.createdAt,
    this.category,
    this.splitDetails,
  });

  factory Expense({
    int? id,
    required int groupId,
    required String groupName,
    required String title,
    required double amount,
    required String paidBy,
    required List<String> splitAmong,
    required DateTime createdAt,
    String? category,
    String? splitDetails,
  }) = _ExpenseImpl;

  factory Expense.fromJson(Map<String, dynamic> jsonSerialization) {
    return Expense(
      id: jsonSerialization['id'] as int?,
      groupId: jsonSerialization['groupId'] as int,
      groupName: jsonSerialization['groupName'] as String,
      title: jsonSerialization['title'] as String,
      amount: (jsonSerialization['amount'] as num).toDouble(),
      paidBy: jsonSerialization['paidBy'] as String,
      splitAmong: _i88t8rgr.Protocol().deserialize<List<String>>(
        jsonSerialization['splitAmong'],
      ),
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      category: jsonSerialization['category'] as String?,
      splitDetails: jsonSerialization['splitDetails'] as String?,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  int groupId;

  String groupName;

  String title;

  double amount;

  String paidBy;

  List<String> splitAmong;

  DateTime createdAt;

  String? category;

  String? splitDetails;

  /// Returns a shallow copy of this [Expense]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  Expense copyWith({
    int? id,
    int? groupId,
    String? groupName,
    String? title,
    double? amount,
    String? paidBy,
    List<String>? splitAmong,
    DateTime? createdAt,
    String? category,
    String? splitDetails,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Expense',
      if (id != null) 'id': id,
      'groupId': groupId,
      'groupName': groupName,
      'title': title,
      'amount': amount,
      'paidBy': paidBy,
      'splitAmong': splitAmong.toJson(),
      'createdAt': createdAt.toJson(),
      if (category != null) 'category': category,
      if (splitDetails != null) 'splitDetails': splitDetails,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'Expense',
      if (id != null) 'id': id,
      'groupId': groupId,
      'groupName': groupName,
      'title': title,
      'amount': amount,
      'paidBy': paidBy,
      'splitAmong': splitAmong.toJson(),
      'createdAt': createdAt.toJson(),
      if (category != null) 'category': category,
      if (splitDetails != null) 'splitDetails': splitDetails,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ExpenseImpl extends Expense {
  _ExpenseImpl({
    int? id,
    required int groupId,
    required String groupName,
    required String title,
    required double amount,
    required String paidBy,
    required List<String> splitAmong,
    required DateTime createdAt,
    String? category,
    String? splitDetails,
  }) : super._(
         id: id,
         groupId: groupId,
         groupName: groupName,
         title: title,
         amount: amount,
         paidBy: paidBy,
         splitAmong: splitAmong,
         createdAt: createdAt,
         category: category,
         splitDetails: splitDetails,
       );

  /// Returns a shallow copy of this [Expense]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  Expense copyWith({
    Object? id = _Undefined,
    int? groupId,
    String? groupName,
    String? title,
    double? amount,
    String? paidBy,
    List<String>? splitAmong,
    DateTime? createdAt,
    Object? category = _Undefined,
    Object? splitDetails = _Undefined,
  }) {
    return Expense(
      id: id is int? ? id : this.id,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      paidBy: paidBy ?? this.paidBy,
      splitAmong: splitAmong ?? this.splitAmong.map((e0) => e0).toList(),
      createdAt: createdAt ?? this.createdAt,
      category: category is String? ? category : this.category,
      splitDetails: splitDetails is String? ? splitDetails : this.splitDetails,
    );
  }
}
