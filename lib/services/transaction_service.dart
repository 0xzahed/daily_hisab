import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction_model.dart';
import 'hive_service.dart';
import 'budget_service.dart';

class TransactionService {
  final _uuid = const Uuid();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final BudgetService _budgetService = BudgetService();

  String? get _userId => _auth.currentUser?.uid;

  Future<void> addTransaction({
    required double amount,
    required String type,
    required String category,
    required DateTime date,
    required String note,
    String? walletId,
  }) async {
    if (_userId == null) throw Exception('User not authenticated');

    final box = HiveService.getTransactionBox();
    final transactionId = _uuid.v4();

    final transaction = TransactionModel(
      id: transactionId,
      amount: amount,
      type: type,
      category: category,
      date: date,
      note: note,
      createdAt: DateTime.now(),
      synced: false,
      userId: _userId!,
      walletId: walletId,
    );

    // Save to Hive (local)
    await box.add(transaction);

    // Update budget if expense
    if (type == 'expense') {
      await _budgetService.updateSpentAmount(category, amount);
    }

    // Save to Firestore (cloud)
    try {
      print(
        '🔥 Saving to Firestore: userId=$_userId, transactionId=$transactionId',
      );
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('transactions')
          .doc(transactionId)
          .set(transaction.toMap());

      transaction.synced = true;
      await transaction.save();
      print('✅ Successfully saved to Firestore!');
    } catch (e) {
      print('❌ Error syncing to Firestore: $e');
      rethrow; // Show error to user
    }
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

    // Update in Firestore
    if (_userId != null) {
      try {
        await _firestore
            .collection('users')
            .doc(_userId)
            .collection('transactions')
            .doc(transaction.id)
            .update(transaction.toMap());

        transaction.synced = true;
        await transaction.save();
      } catch (e) {
        print('Error updating in Firestore: $e');
      }
    }
  }

  Future<void> deleteTransaction(TransactionModel transaction) async {
    // Delete from Firestore
    if (_userId != null) {
      try {
        await _firestore
            .collection('users')
            .doc(_userId)
            .collection('transactions')
            .doc(transaction.id)
            .delete();
      } catch (e) {
        print('Error deleting from Firestore: $e');
      }
    }

    // Delete from Hive
    await transaction.delete();
  }

  // Load transactions from Firestore
  Future<void> syncFromFirestore() async {
    if (_userId == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('transactions')
          .get();

      final box = HiveService.getTransactionBox();

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final transaction = TransactionModel.fromMap(data);

        // Check if transaction already exists in Hive
        final existingIndex = box.values.toList().indexWhere(
          (t) => t.id == transaction.id,
        );

        if (existingIndex == -1) {
          await box.add(transaction);
        } else {
          final existing = box.getAt(existingIndex);
          if (existing != null) {
            existing.amount = transaction.amount;
            existing.type = transaction.type;
            existing.category = transaction.category;
            existing.date = transaction.date;
            existing.note = transaction.note;
            existing.synced = true;
            await existing.save();
          }
        }
      }
    } catch (e) {
      print('Error syncing from Firestore: $e');
    }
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

  Map<String, double> getCategoryWiseExpense(
    List<TransactionModel> transactions,
  ) {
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
