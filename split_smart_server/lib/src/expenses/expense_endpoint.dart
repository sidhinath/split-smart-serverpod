import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class ExpenseEndpoint extends Endpoint {
  // नया खर्चा डेटाबेस में सेव करने के लिए
  Future<void> addExpense(Session session, Expense expense) async {
    await Expense.db.insertRow(session, expense);
  }

  // डेटाबेस से सारे खर्चे वापस लाने के लिए
  Future<List<Expense>> getExpenses(Session session) async {
    return await Expense.db.find(
      session,
      orderBy: (t) => t.createdAt,
    );
  }

  // किसी खर्चे को डिलीट करने के लिए
  Future<void> deleteExpense(Session session, Expense expense) async {
    await Expense.db.deleteRow(session, expense);
  }
}
