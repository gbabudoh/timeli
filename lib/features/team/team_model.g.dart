// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'team_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TeamAdapter extends TypeAdapter<Team> {
  @override
  final int typeId = 6;

  @override
  Team read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Team()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..description = fields[2] as String?
      ..members = (fields[3] as List).cast<TeamMember>()
      ..color = fields[4] as String?
      ..createdAt = fields[5] as DateTime
      ..updatedAt = fields[6] as DateTime;
  }

  @override
  void write(BinaryWriter writer, Team obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.members)
      ..writeByte(4)
      ..write(obj.color)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeamAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TeamMemberAdapter extends TypeAdapter<TeamMember> {
  @override
  final int typeId = 7;

  @override
  TeamMember read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TeamMember()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..email = fields[2] as String?
      ..timeZone = fields[3] as String
      ..city = fields[4] as String
      ..role = fields[5] as String?
      ..workStartHour = fields[6] as int
      ..workEndHour = fields[7] as int
      ..workDays = (fields[8] as List).cast<int>()
      ..isActive = fields[9] as bool;
  }

  @override
  void write(BinaryWriter writer, TeamMember obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.timeZone)
      ..writeByte(4)
      ..write(obj.city)
      ..writeByte(5)
      ..write(obj.role)
      ..writeByte(6)
      ..write(obj.workStartHour)
      ..writeByte(7)
      ..write(obj.workEndHour)
      ..writeByte(8)
      ..write(obj.workDays)
      ..writeByte(9)
      ..write(obj.isActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeamMemberAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
