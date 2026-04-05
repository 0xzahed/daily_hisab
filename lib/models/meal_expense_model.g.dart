// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meal_expense_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MealExpenseModelAdapter extends TypeAdapter<MealExpenseModel> {
  @override
  final int typeId = 6;

  @override
  MealExpenseModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MealExpenseModel(
      id: fields[0] as String,
      amount: fields[1] as double,
      dateTime: fields[2] as DateTime,
      description: fields[3] as String,
      userId: fields[4] as String,
      synced: fields[5] as bool,
      createdAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, MealExpenseModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.dateTime)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.userId)
      ..writeByte(5)
      ..write(obj.synced)
      ..writeByte(6)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealExpenseModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
