import 'package:flutter/foundation.dart';
import '../models/transaction_model.dart';
import 'transaction_service.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionService _transactionService = TransactionService();

  List<TransactionModel> _transactions = [];

  List<TransactionModel> get transactions => _transactions;

  TransactionProvider() {
    loadTransactions();
    syncFromFirestore();
  }

  void loadTransactions() {
    _transactions = _transactionService.getAllTransactions();
    notifyListeners();
  }

  Future<void> syncFromFirestore() async {
    await _transactionService.syncFromFirestore();
    loadTransactions();
  }

  Future<void> addTransaction({
    required double amount,
    required String type,
    required String category,
    required DateTime date,
    required String note,
    String? walletId,
  }) async {
    await _transactionService.addTransaction(
      amount: amount,
      type: type,
      category: category,
      date: date,
      note: note,
      walletId: walletId,
    );
    loadTransactions();
  }

  Future<void> updateTransaction(
    TransactionModel transaction, {
    double? amount,
    String? type,
    String? category,
    DateTime? date,
    String? note,
  }) async {
    await _transactionService.updateTransaction(
      transaction,
      amount: amount,
      type: type,
      category: category,
      date: date,
      note: note,
    );
    loadTransactions();
  }

  Future<void> deleteTransaction(TransactionModel transaction) async {
    await _transactionService.deleteTransaction(transaction);
    loadTransactions();
  }

  List<TransactionModel> getTransactionsByDate(DateTime date) {
    return _transactionService.getTransactionsByDate(date);
  }

  List<TransactionModel> getTransactionsByMonth(int year, int month) {
    return _transactionService.getTransactionsByMonth(year, month);
  }

  double getTotalIncome(List<TransactionModel> transactions) {
    return _transactionService.getTotalIncome(transactions);
  }

  double getTotalExpense(List<TransactionModel> transactions) {
    return _transactionService.getTotalExpense(transactions);
  }

  Map<String, double> getCategoryWiseExpense(
    List<TransactionModel> transactions,
  ) {
    return _transactionService.getCategoryWiseExpense(transactions);
  }
}
