import 'dart:math';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

class ExpenseEndpoint extends Endpoint {
  Future<ExpenseGroup> createGroup(Session session, ExpenseGroup group) {
    return ExpenseGroup.db.insertRow(session, group);
  }

  Future<List<ExpenseGroup>> getGroups(Session session) {
    return ExpenseGroup.db.find(session, orderBy: (t) => t.id);
  }

  Future<ExpenseGroup> updateGroup(Session session, ExpenseGroup group) {
    return ExpenseGroup.db.updateRow(session, group);
  }

  /// Deletes a group together with all of its expenses.
  Future<void> deleteGroup(Session session, int groupId) async {
    await Expense.db.deleteWhere(
      session,
      where: (t) => t.groupId.equals(groupId),
    );
    await ExpenseGroup.db.deleteWhere(
      session,
      where: (t) => t.id.equals(groupId),
    );
  }

  Future<Expense> updateExpense(Session session, Expense expense) {
    if (expense.amountPaise <= 0 || expense.splitBetween.isEmpty) {
      throw ArgumentError('Amount and members are required');
    }
    return Expense.db.updateRow(session, expense);
  }

  Future<void> deleteExpense(Session session, int expenseId) async {
    await Expense.db.deleteWhere(
      session,
      where: (t) => t.id.equals(expenseId),
    );
  }

  Future<Expense> addExpense(Session session, Expense expense) {
    if (expense.amountPaise <= 0 || expense.splitBetween.isEmpty) {
      throw ArgumentError('Amount and members are required');
    }
    return Expense.db.insertRow(session, expense);
  }

  Future<List<Expense>> getExpenses(Session session, int groupId) {
    return Expense.db.find(
      session,
      where: (t) => t.groupId.equals(groupId),
      orderBy: (t) => t.id,
    );
  }

  /// Returns lines like "Aman pays Riya Rs 250.00".
  Future<List<String>> settleUp(Session session, int groupId) async {
    final expenses = await getExpenses(session, groupId);

    // Positive balance: should receive. Negative: should pay.
    final balance = <String, int>{};
    for (final e in expenses) {
      balance[e.paidBy] = (balance[e.paidBy] ?? 0) + e.amountPaise;

      final count = e.splitBetween.length;
      for (var i = 0; i < count; i++) {
        // Spread leftover paise over the first few members.
        final share =
            e.amountPaise ~/ count + (i < e.amountPaise % count ? 1 : 0);
        final name = e.splitBetween[i];
        balance[name] = (balance[name] ?? 0) - share;
      }
    }

    final debtors = balance.keys.where((n) => balance[n]! < 0).toList();
    final creditors = balance.keys.where((n) => balance[n]! > 0).toList();

    final result = <String>[];
    var d = 0;
    var c = 0;
    while (d < debtors.length && c < creditors.length) {
      final from = debtors[d];
      final to = creditors[c];
      final amount = min(-balance[from]!, balance[to]!);

      result.add('$from pays $to Rs ${(amount / 100).toStringAsFixed(2)}');
      balance[from] = balance[from]! + amount;
      balance[to] = balance[to]! - amount;

      if (balance[from] == 0) d++;
      if (balance[to] == 0) c++;
    }
    return result;
  }
}
