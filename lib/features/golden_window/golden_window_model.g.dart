// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'golden_window_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SchedulingGroupAdapter extends TypeAdapter<SchedulingGroup> {
  @override
  final int typeId = 2;

  @override
  SchedulingGroup read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SchedulingGroup()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..timeZones = (fields[2] as List).cast<String>()
      ..startHour = fields[3] as int
      ..endHour = fields[4] as int
      ..preferredDays = (fields[5] as List).cast<String>()
      ..meetingDuration = fields[6] as int
      ..createdAt = fields[7] as DateTime
      ..updatedAt = fields[8] as DateTime;
  }

  @override
  void write(BinaryWriter writer, SchedulingGroup obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.timeZones)
      ..writeByte(3)
      ..write(obj.startHour)
      ..writeByte(4)
      ..write(obj.endHour)
      ..writeByte(5)
      ..write(obj.preferredDays)
      ..writeByte(6)
      ..write(obj.meetingDuration)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SchedulingGroupAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
