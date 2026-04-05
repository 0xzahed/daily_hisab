import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import '../models/wallet_model.dart';
import '../models/person_model.dart';
import '../models/dena_paona_model.dart';
import '../models/budget_model.dart';
import '../models/meal_expense_model.dart';

class HiveService {
  static const String transactionBoxName = 'transactions';
  static const String walletBoxName = 'wallets';
  static const String personBoxName = 'persons';
  static const String denaPaonaBoxName = 'dena_paona';
  static const String budgetBoxName = 'budgets';
  static const String mealExpenseBoxName = 'meal_expenses';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register all adapters
    Hive.registerAdapter(TransactionModelAdapter());
    Hive.registerAdapter(WalletModelAdapter());
    Hive.registerAdapter(PersonModelAdapter());
    Hive.registerAdapter(DenaPaonaModelAdapter());
    Hive.registerAdapter(BudgetModelAdapter());
    Hive.registerAdapter(MealExpenseModelAdapter());

    // Open all boxes
    await Hive.openBox<TransactionModel>(transactionBoxName);
    await Hive.openBox<WalletModel>(walletBoxName);
    await Hive.openBox<PersonModel>(personBoxName);
    await Hive.openBox<DenaPaonaModel>(denaPaonaBoxName);
    await Hive.openBox<BudgetModel>(budgetBoxName);
    await Hive.openBox<MealExpenseModel>(mealExpenseBoxName);
  }

  static Box<TransactionModel> getTransactionBox() {
    return Hive.box<TransactionModel>(transactionBoxName);
  }

  static Box<WalletModel> getWalletBox() {
    return Hive.box<WalletModel>(walletBoxName);
  }

  static Box<PersonModel> getPersonBox() {
    return Hive.box<PersonModel>(personBoxName);
  }

  static Box<DenaPaonaModel> getDenaPaonaBox() {
    return Hive.box<DenaPaonaModel>(denaPaonaBoxName);
  }

  static Box<BudgetModel> getBudgetBox() {
    return Hive.box<BudgetModel>(budgetBoxName);
  }

  static Box<MealExpenseModel> getMealExpenseBox() {
    return Hive.box<MealExpenseModel>(mealExpenseBoxName);
  }
}
