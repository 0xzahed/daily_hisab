import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 4)
class BudgetModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String category; // overall or specific category

  @HiveField(2)
  late double amount;

  @HiveField(3)
  late double spent;

  @HiveField(4)
  late int month;

  @HiveField(5)
  late int year;

  @HiveField(6)
  late String userId;

  @HiveField(7)
  late DateTime createdAt;

  BudgetModel({
    required this.id,
    required this.category,
    required this.amount,
    this.spent = 0.0,
    required this.month,
    required this.year,
    required this.userId,
    required this.createdAt,
  });

  double get remaining => amount - spent;
  double get percentage => amount > 0 ? (spent / amount) * 100 : 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'amount': amount,
      'spent': spent,
      'month': month,
      'year': year,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toJson() => toMap();

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] ?? '',
      category: map['category'] ?? 'overall',
      amount: (map['amount'] ?? 0.0).toDouble(),
      spent: (map['spent'] ?? 0.0).toDouble(),
      month: map['month'] ?? DateTime.now().month,
      year: map['year'] ?? DateTime.now().year,
      userId: map['userId'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  factory BudgetModel.fromJson(Map<String, dynamic> json) =>
      BudgetModel.fromMap(json);
}
