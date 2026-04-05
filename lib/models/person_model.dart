import 'package:hive/hive.dart';

part 'person_model.g.dart';

@HiveType(typeId: 2)
class PersonModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String? contact;

  @HiveField(3)
  late double totalReceivable; // Amount user will receive

  @HiveField(4)
  late double totalPayable; // Amount user needs to pay

  @HiveField(5)
  late String userId;

  @HiveField(6)
  late DateTime createdAt;

  PersonModel({
    required this.id,
    required this.name,
    this.contact,
    this.totalReceivable = 0.0,
    this.totalPayable = 0.0,
    required this.userId,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'contact': contact,
      'totalReceivable': totalReceivable,
      'totalPayable': totalPayable,
      'userId': userId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toJson() => toMap();

  factory PersonModel.fromMap(Map<String, dynamic> map) {
    return PersonModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      contact: map['contact'],
      totalReceivable: (map['totalReceivable'] ?? 0.0).toDouble(),
      totalPayable: (map['totalPayable'] ?? 0.0).toDouble(),
      userId: map['userId'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
    );
  }

  factory PersonModel.fromJson(Map<String, dynamic> json) =>
      PersonModel.fromMap(json);
}
