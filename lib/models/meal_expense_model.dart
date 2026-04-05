import 'package:hive/hive.dart';

part 'meal_expense_model.g.dart';

@HiveType(typeId: 6)
class MealExpenseModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late double amount;

  @HiveField(2)
  late DateTime dateTime;

  @HiveField(3)
  late String description;

  @HiveField(4)
  late String userId;

  @HiveField(5)
  late bool synced;

  @HiveField(6)
  late DateTime createdAt;

  MealExpenseModel({
    required this.id,
    required this.amount,
    required this.dateTime,
    required this.description,
    this.userId = '',
    this.synced = false,
    required this.createdAt,
  });

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'dateTime': dateTime.millisecondsSinceEpoch,
      'description': description,
      'userId': userId,
      'synced': synced,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  // Create from Map (Firebase)
  factory MealExpenseModel.fromMap(Map<String, dynamic> map) {
    return MealExpenseModel(
      id: map['id'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['dateTime'] ?? 0),
      description: map['description'] ?? '',
      userId: map['userId'] ?? '',
      synced: map['synced'] ?? false,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
    );
  }

  // Create a copy with optional modifications
  MealExpenseModel copyWith({
    String? id,
    double? amount,
    DateTime? dateTime,
    String? description,
    String? userId,
    bool? synced,
    DateTime? createdAt,
  }) {
    return MealExpenseModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      dateTime: dateTime ?? this.dateTime,
      description: description ?? this.description,
      userId: userId ?? this.userId,
      synced: synced ?? this.synced,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
