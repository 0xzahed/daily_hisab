import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/budget_model.dart';
import 'hive_service.dart';

class BudgetService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  // Add budget
  Future<void> addBudget(BudgetModel budget) async {
    if (_userId == null) throw Exception('User not logged in');

    final box = HiveService.getBudgetBox();
    await box.put(budget.id, budget);

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('budgets')
          .doc(budget.id)
          .set(budget.toJson());
      print('✅ Budget saved to Firestore');
    } catch (e) {
      print('❌ Error saving budget to Firestore: $e');
    }
  }

  // Update budget
  Future<void> updateBudget(BudgetModel budget) async {
    if (_userId == null) throw Exception('User not logged in');

    final box = HiveService.getBudgetBox();
    await box.put(budget.id, budget);

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('budgets')
          .doc(budget.id)
          .update(budget.toJson());
      print('✅ Budget updated in Firestore');
    } catch (e) {
      print('❌ Error updating budget in Firestore: $e');
    }
  }

  // Delete budget
  Future<void> deleteBudget(String budgetId) async {
    if (_userId == null) throw Exception('User not logged in');

    final box = HiveService.getBudgetBox();
    await box.delete(budgetId);

    try {
      await _firestore
          .collection('users')
          .doc(_userId)
          .collection('budgets')
          .doc(budgetId)
          .delete();
      print('✅ Budget deleted from Firestore');
    } catch (e) {
      print('❌ Error deleting budget from Firestore: $e');
    }
  }

  // Get all budgets
  List<BudgetModel> getAllBudgets() {
    final box = HiveService.getBudgetBox();
    return box.values.where((b) => b.userId == _userId).toList();
  }

  // Get current month budgets
  List<BudgetModel> getCurrentMonthBudgets() {
    final now = DateTime.now();
    final budgets = getAllBudgets();
    return budgets
        .where((b) => b.month == now.month && b.year == now.year)
        .toList();
  }

  // Get budget by category for current month
  BudgetModel? getBudgetByCategory(String category) {
    final now = DateTime.now();
    final budgets = getAllBudgets();
    try {
      return budgets.firstWhere(
        (b) =>
            b.category == category &&
            b.month == now.month &&
            b.year == now.year,
      );
    } catch (e) {
      return null;
    }
  }

  // Update spent amount when transaction is added
  Future<void> updateSpentAmount(String category, double amount) async {
    final budget = getBudgetByCategory(category);
    if (budget == null) return;

    budget.spent += amount;
    await updateBudget(budget);
  }

  // Check if budget is exceeded
  bool isBudgetExceeded(String category) {
    final budget = getBudgetByCategory(category);
    if (budget == null) return false;
    return budget.percentage > 100;
  }

  // Sync from Firestore
  Future<void> syncFromFirestore() async {
    if (_userId == null) return;

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(_userId)
          .collection('budgets')
          .get();

      final box = HiveService.getBudgetBox();
      for (var doc in snapshot.docs) {
        final budget = BudgetModel.fromJson(doc.data());
        await box.put(budget.id, budget);
      }
      print('✅ Budgets synced from Firestore');
    } catch (e) {
      print('❌ Error syncing budgets from Firestore: $e');
    }
  }
}
