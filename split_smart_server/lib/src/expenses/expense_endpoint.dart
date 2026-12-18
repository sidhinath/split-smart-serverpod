import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

class ExpenseEndpoint extends Endpoint {
  static const _codeChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static final _random = Random();

  String _generateCode() {
    return List.generate(
      6,
      (_) => _codeChars[_random.nextInt(_codeChars.length)],
    ).join();
  }

  Future<String> _generateUniqueGroupCode(Session session) async {
    for (var i = 0; i < 20; i++) {
      final code = _generateCode();
      final existing = await Group.db.findFirstRow(
        session,
        where: (t) => t.code.equals(code),
      );
      if (existing == null) return code;
    }
    throw Exception('Failed to generate a unique group code.');
  }

  /// Creates a new group and returns it with a unique 6-character code.
  Future<Group> createGroup(Session session, String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw Exception('Group name cannot be empty.');
    }

    final code = await _generateUniqueGroupCode(session);
    final group = Group(name: trimmedName, code: code);
    return await Group.db.insertRow(session, group);
  }

  /// Fetches a group by its join code.
  Future<Group> joinGroup(Session session, String code) async {
    final normalizedCode = code.trim().toUpperCase();
    final group = await Group.db.findFirstRow(
      session,
      where: (t) => t.code.equals(normalizedCode),
    );

    if (group == null) {
      throw Exception('Group not found for code: $normalizedCode');
    }

    return group;
  }

  static double _roundCurrency(double value) {
    final rounded = double.parse(value.toStringAsFixed(2));
    return rounded == 0 ? 0.0 : rounded;
  }

  // नया खर्चा डेटाबेस में सेव करने के लिए
  Future<void> addExpense(Session session, Expense expense) async {
    expense.amount = _roundCurrency(expense.amount);
    if (expense.amount < 0) {
      throw Exception('Expense amount cannot be negative.');
    }
    await Expense.db.insertRow(session, expense);
  }

  // डेटाबेस से सारे खर्चे वापस लाने के लिए
  Future<List<Expense>> getExpenses(Session session, {int? groupId}) async {
    return await Expense.db.find(
      session,
      where: groupId == null ? null : (t) => t.groupId.equals(groupId),
      orderBy: (t) => t.createdAt,
    );
  }

  // किसी खर्चे को डिलीट करने के लिए
  Future<void> deleteExpense(Session session, Expense expense) async {
    await Expense.db.deleteRow(session, expense);
  }

  /// Adds a member profile for a group.
  Future<MemberProfile> addMember(
    Session session,
    MemberProfile member,
  ) async {
    return await MemberProfile.db.insertRow(session, member);
  }

  /// Returns member profiles for a group.
  Future<List<MemberProfile>> getMembers(Session session, int groupId) async {
    return await MemberProfile.db.find(
      session,
      where: (t) => t.groupId.equals(groupId),
    );
  }

  /// Returns settlements for a group, oldest first.
  Future<List<Settlement>> getSettlements(Session session, int groupId) async {
    return await Settlement.db.find(
      session,
      where: (t) => t.groupId.equals(groupId),
      orderBy: (t) => t.createdAt,
    );
  }

  /// Creates a pending settlement record for a group.
  Future<Settlement> createSettlement(
    Session session,
    Settlement settlement,
  ) async {
    final from = settlement.fromMember.trim();
    final to = settlement.toMember.trim();
    final amount = _roundCurrency(settlement.amount);
    if (from.isEmpty || to.isEmpty) {
      throw Exception('Settlement members cannot be empty.');
    }
    if (from.toLowerCase() == to.toLowerCase()) {
      throw Exception('Payer and receiver must be different members.');
    }
    if (amount < 0.01) {
      throw Exception('Settlement amount must be at least 0.01.');
    }
    settlement.fromMember = from;
    settlement.toMember = to;
    settlement.amount = amount;
    settlement.status = 'pending';
    return await Settlement.db.insertRow(session, settlement);
  }

  /// Marks a settlement as paid and optionally stores a UTR/reference note.
  Future<Settlement> markAsPaid(
    Session session,
    int settlementId,
    String? utrNote,
  ) async {
    final settlement = await Settlement.db.findById(session, settlementId);
    if (settlement == null) {
      throw Exception('Settlement not found: $settlementId');
    }
    final currentStatus = settlement.status.trim().toLowerCase();
    if (currentStatus == 'confirmed' || currentStatus == 'settled') {
      throw Exception('Cannot modify a confirmed settlement: $settlementId');
    }

    settlement.status = 'paid';
    settlement.utrNote = utrNote?.trim().isEmpty == true
        ? null
        : utrNote?.trim();
    return await Settlement.db.updateRow(session, settlement);
  }

  /// Confirms that a settlement payment was received.
  Future<Settlement> confirmReceipt(Session session, int settlementId) async {
    final settlement = await Settlement.db.findById(session, settlementId);
    if (settlement == null) {
      throw Exception('Settlement not found: $settlementId');
    }
    final currentStatus = settlement.status.trim().toLowerCase();
    if (currentStatus == 'confirmed' || currentStatus == 'settled') {
      return settlement;
    }

    settlement.status = 'confirmed';
    return await Settlement.db.updateRow(session, settlement);
  }
}
