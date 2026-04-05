import 'package:hive/hive.dart';

part 'dena_paona_model.g.dart';

@HiveType(typeId: 3)
class DenaPaonaModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String personId;

  @HiveField(2)
  late String personName;

  @HiveField(3)
  late double amount;

  @HiveField(4)
  late String type; // receivable or payable

  @HiveField(5)
  late String status; // pending or paid

  @HiveField(6)
  late DateTime date;

  @HiveField(7)
  late DateTime? dueDate;

  @HiveField(8)
  late String note;

  @HiveField(9)
  late String userId;

  @HiveField(10)
  late DateTime createdAt;

  DenaPaonaModel({
    required this.id,
    required this.personId,
    required this.personName,
    required this.amount,
    required this.type,
    this.status = 'pending',
    required this.date,
    this.dueDate,
    this.note = '',
    required this.userId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'personId': personId,
      'personName': personName,
      'amount': amount,
      'type': type,
      'status': status,
      'date': date.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'note': note,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toJson() => toMap();

  factory DenaPaonaModel.fromMap(Map<String, dynamic> map) {
    return DenaPaonaModel(
      id: map['id'] ?? '',
      personId: map['personId'] ?? '',
      personName: map['personName'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      type: map['type'] ?? 'receivable',
      status: map['status'] ?? 'pending',
      date: DateTime.parse(map['date']),
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate']) : null,
      note: map['note'] ?? '',
      userId: map['userId'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  factory DenaPaonaModel.fromJson(Map<String, dynamic> json) =>
      DenaPaonaModel.fromMap(json);
}
