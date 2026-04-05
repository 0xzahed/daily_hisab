import 'package:hive/hive.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: 0)
class TransactionModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late double amount;

  @HiveField(2)
  late String type; // 'income' or 'expense'

  @HiveField(3)
  late String category;

  @HiveField(4)
  late DateTime date;

  @HiveField(5)
  late String note;

  @HiveField(6)
  late DateTime createdAt;

  @HiveField(7)
  late bool synced;

  @HiveField(8)
  late String userId;

  @HiveField(9)
  String? walletId;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    required this.note,
    required this.createdAt,
    this.synced = false,
    this.userId = '',
    this.walletId,
  });

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'type': type,
      'category': category,
      'date': date.toIso8601String(),
      'note': note,
      'createdAt': createdAt.toIso8601String(),
      'synced': synced,
      'userId': userId,
      'walletId': walletId,
    };
  }

  // Create from Map for Firebase
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      type: map['type'] ?? 'expense',
      category: map['category'] ?? 'Others',
      date: DateTime.parse(map['date']),
      note: map['note'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
      synced: map['synced'] ?? false,
      userId: map['userId'] ?? '',
      walletId: map['walletId'],
    );
  }
}
