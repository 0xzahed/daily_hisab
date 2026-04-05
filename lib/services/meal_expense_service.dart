import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/meal_expense_model.dart';

class MealExpenseService extends ChangeNotifier {
  static const String mealExpenseBoxName = 'meal_expenses';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  String _currentUserId = '';

  void setUserId(String userId) {
    _currentUserId = userId;
    notifyListeners();
  }

  // Get box
  Box<MealExpenseModel> getMealExpenseBox() {
    return Hive.box<MealExpenseModel>(mealExpenseBoxName);
  }

  // Add meal expense
  Future<void> addMealExpense({
    required double amount,
    required DateTime dateTime,
    required String description,
  }) async {
    try {
      final expense = MealExpenseModel(
        id: _uuid.v4(),
        amount: amount,
        dateTime: dateTime,
        description: description,
        userId: _currentUserId,
        synced: false,
        createdAt: DateTime.now(),
      );

      // Save to local storage
      final box = getMealExpenseBox();
      await box.put(expense.id, expense);

      // Sync to Firebase if user is logged in
      if (_currentUserId.isNotEmpty) {
        await _syncToFirebase(expense);
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error adding meal expense: $e');
      rethrow;
    }
  }

  // Update meal expense
  Future<void> updateMealExpense(MealExpenseModel expense) async {
    try {
      final updatedExpense = expense.copyWith(synced: false);
      final box = getMealExpenseBox();
      await box.put(updatedExpense.id, updatedExpense);

      // Sync to Firebase
      if (_currentUserId.isNotEmpty) {
        await _syncToFirebase(updatedExpense);
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error updating meal expense: $e');
      rethrow;
    }
  }

  // Delete meal expense
  Future<void> deleteMealExpense(String id) async {
    try {
      final box = getMealExpenseBox();
      await box.delete(id);

      // Delete from Firebase
      if (_currentUserId.isNotEmpty) {
        await _firestore
            .collection('users')
            .doc(_currentUserId)
            .collection('meal_expenses')
            .doc(id)
            .delete();
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting meal expense: $e');
      rethrow;
    }
  }

  // Get all meal expenses
  List<MealExpenseModel> getAllMealExpenses() {
    final box = getMealExpenseBox();
    return box.values.toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
  }

  // Get meal expenses for a specific month
  List<MealExpenseModel> getMealExpensesByMonth(int year, int month) {
    final expenses = getAllMealExpenses();
    return expenses.where((expense) {
      return expense.dateTime.year == year && expense.dateTime.month == month;
    }).toList();
  }

  // Get meal expenses for a date range
  List<MealExpenseModel> getMealExpensesByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) {
    final expenses = getAllMealExpenses();
    return expenses.where((expense) {
      return expense.dateTime.isAfter(
            startDate.subtract(const Duration(days: 1)),
          ) &&
          expense.dateTime.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  // Get total meal expenses for a month
  double getTotalMealExpensesForMonth(int year, int month) {
    final expenses = getMealExpensesByMonth(year, month);
    return expenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  // Get daily totals for a month (for chart)
  Map<int, double> getDailyTotalsForMonth(int year, int month) {
    final expenses = getMealExpensesByMonth(year, month);
    final Map<int, double> dailyTotals = {};

    for (var expense in expenses) {
      final day = expense.dateTime.day;
      dailyTotals[day] = (dailyTotals[day] ?? 0.0) + expense.amount;
    }

    return dailyTotals;
  }

  // Sync to Firebase
  Future<void> _syncToFirebase(MealExpenseModel expense) async {
    try {
      await _firestore
          .collection('users')
          .doc(_currentUserId)
          .collection('meal_expenses')
          .doc(expense.id)
          .set(expense.toMap());

      // Update synced status
      final updatedExpense = expense.copyWith(synced: true);
      final box = getMealExpenseBox();
      await box.put(updatedExpense.id, updatedExpense);
    } catch (e) {
      debugPrint('Error syncing meal expense to Firebase: $e');
    }
  }

  // Sync all unsynced expenses
  Future<void> syncAllExpenses() async {
    if (_currentUserId.isEmpty) return;

    try {
      final box = getMealExpenseBox();
      final unsyncedExpenses = box.values.where((e) => !e.synced).toList();

      for (var expense in unsyncedExpenses) {
        await _syncToFirebase(expense);
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error syncing all meal expenses: $e');
    }
  }

  // Load expenses from Firebase
  Future<void> loadFromFirebase() async {
    if (_currentUserId.isEmpty) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_currentUserId)
          .collection('meal_expenses')
          .get();

      final box = getMealExpenseBox();

      for (var doc in snapshot.docs) {
        final expense = MealExpenseModel.fromMap(doc.data());
        await box.put(expense.id, expense);
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading meal expenses from Firebase: $e');
    }
  }
}
