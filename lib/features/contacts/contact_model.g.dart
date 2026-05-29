// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TimeZoneContactAdapter extends TypeAdapter<TimeZoneContact> {
  @override
  final int typeId = 4;

  @override
  TimeZoneContact read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TimeZoneContact()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..phoneNumber = fields[2] as String?
      ..email = fields[3] as String?
      ..timeZone = fields[4] as String
      ..city = fields[5] as String
      ..country = fields[6] as String?
      ..avatarUrl = fields[7] as String?
      ..isFavorite = fields[8] as bool
      ..notes = fields[9] as String?
      ..tags = (fields[10] as List).cast<String>()
      ..workStartHour = fields[11] as int
      ..workEndHour = fields[12] as int
      ..workDays = (fields[13] as List).cast<int>()
      ..createdAt = fields[14] as DateTime
      ..lastContactedAt = fields[15] as DateTime?
      ..availabilityPreference = fields[16] as ContactAvailabilityPreference;
  }

  @override
  void write(BinaryWriter writer, TimeZoneContact obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.phoneNumber)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.timeZone)
      ..writeByte(5)
      ..write(obj.city)
      ..writeByte(6)
      ..write(obj.country)
      ..writeByte(7)
      ..write(obj.avatarUrl)
      ..writeByte(8)
      ..write(obj.isFavorite)
      ..writeByte(9)
      ..write(obj.notes)
      ..writeByte(10)
      ..write(obj.tags)
      ..writeByte(11)
      ..write(obj.workStartHour)
      ..writeByte(12)
      ..write(obj.workEndHour)
      ..writeByte(13)
      ..write(obj.workDays)
      ..writeByte(14)
      ..write(obj.createdAt)
      ..writeByte(15)
      ..write(obj.lastContactedAt)
      ..writeByte(16)
      ..write(obj.availabilityPreference);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeZoneContactAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ContactAvailabilityPreferenceAdapter
    extends TypeAdapter<ContactAvailabilityPreference> {
  @override
  final int typeId = 5;

  @override
  ContactAvailabilityPreference read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ContactAvailabilityPreference.businessHours;
      case 1:
        return ContactAvailabilityPreference.anytime;
      case 2:
        return ContactAvailabilityPreference.custom;
      default:
        return ContactAvailabilityPreference.businessHours;
    }
  }

  @override
  void write(BinaryWriter writer, ContactAvailabilityPreference obj) {
    switch (obj) {
      case ContactAvailabilityPreference.businessHours:
        writer.writeByte(0);
        break;
      case ContactAvailabilityPreference.anytime:
        writer.writeByte(1);
        break;
      case ContactAvailabilityPreference.custom:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContactAvailabilityPreferenceAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
