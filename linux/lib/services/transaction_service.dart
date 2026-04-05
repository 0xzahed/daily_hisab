import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import 'hive_service.dart';

class TransactionService {
  final _uuid = const Uuid();

  Future<void> addTransaction({
    required double amount,
    required String type,
    required String category,
    required DateTime date,
    required String note,
  }) async {
    final box = HiveService.getTransactionBox();
    
    final transaction = TransactionModel(
      id: _uuid.v4(),
      amount: amount,
      type: type,
      category: category,
      date: date,
      note: note,
      createdAt: DateTime.now(),
      synced: false,
    );

    await box.add(transaction);
  }

  Future<void> updateTransaction(
    TransactionModel transaction, {
    double? amount,
    String? type,
    String? category,
    DateTime? date,
    String? note,
  }) async {
    transaction.amount = amount ?? transaction.amount;
    transaction.type = type ?? transaction.type;
    transaction.category = category ?? transaction.category;
    transaction.date = date ?? transaction.date;
    transaction.note = note ?? transaction.note;
    transaction.synced = false;
    
    await transaction.save();
  }

  Future<void> deleteTransaction(TransactionModel transaction) async {
    await transaction.delete();
  }

  List<TransactionModel> getAllTransactions() {
    final box = HiveService.getTransactionBox();
    return box.values.toList();
  }

  List<TransactionModel> getTransactionsByDate(DateTime date) {
    final box = HiveService.getTransactionBox();
    return box.values.where((transaction) {
      return transaction.date.year == date.year &&
          transaction.date.month == date.month &&
          transaction.date.day == date.day;
    }).toList();
  }

  List<TransactionModel> getTransactionsByMonth(int year, int month) {
    final box = HiveService.getTransactionBox();
    return box.values.where((transaction) {
      return transaction.date.year == year && transaction.date.month == month;
    }).toList();
  }

  double getTotalIncome(List<TransactionModel> transactions) {
    return transactions
        .where((t) => t.type == 'income')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getTotalExpense(List<TransactionModel> transactions) {
    return transactions
        .where((t) => t.type == 'expense')
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  Map<String, double> getCategoryWiseExpense(List<TransactionModel> transactions) {
    final Map<String, double> categoryExpenses = {};
    
    for (var transaction in transactions) {
      if (transaction.type == 'expense') {
        categoryExpenses[transaction.category] = 
            (categoryExpenses[transaction.category] ?? 0) + transaction.amount;
      }
    }
    
    return categoryExpenses;
  }
}
