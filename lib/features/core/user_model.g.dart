// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 0;

  @override
  User read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return User()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..email = fields[2] as String
      ..profileImageUrl = fields[3] as String?
      ..voiceEnabled = fields[4] as bool
      ..preferredVoice = fields[5] as String
      ..notificationsEnabled = fields[6] as bool
      ..defaultTimeZone = fields[7] as String
      ..use24HourFormat = fields[8] as bool
      ..savedCities = (fields[9] as List).cast<String>()
      ..workingHoursStart = fields[10] as int
      ..workingHoursEnd = fields[11] as int
      ..preferredMeetingDays = (fields[12] as List).cast<String>()
      ..createdAt = fields[13] as DateTime
      ..updatedAt = fields[14] as DateTime;
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.email)
      ..writeByte(3)
      ..write(obj.profileImageUrl)
      ..writeByte(4)
      ..write(obj.voiceEnabled)
      ..writeByte(5)
      ..write(obj.preferredVoice)
      ..writeByte(6)
      ..write(obj.notificationsEnabled)
      ..writeByte(7)
      ..write(obj.defaultTimeZone)
      ..writeByte(8)
      ..write(obj.use24HourFormat)
      ..writeByte(9)
      ..write(obj.savedCities)
      ..writeByte(10)
      ..write(obj.workingHoursStart)
      ..writeByte(11)
      ..write(obj.workingHoursEnd)
      ..writeByte(12)
      ..write(obj.preferredMeetingDays)
      ..writeByte(13)
      ..write(obj.createdAt)
      ..writeByte(14)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
