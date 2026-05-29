// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pulse_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PulseDataAdapter extends TypeAdapter<PulseData> {
  @override
  final int typeId = 1;

  @override
  PulseData read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PulseData()
      ..id = fields[0] as String
      ..timeZone = fields[1] as String
      ..cityName = fields[2] as String
      ..countryName = fields[3] as String
      ..currentWeather = fields[4] as String?
      ..localHoliday = fields[5] as String?
      ..culturalNote = fields[6] as String?
      ..businessHours = fields[7] as String?
      ..popularActivity = fields[8] as String?
      ..pulseStatement = fields[9] as String
      ..lastUpdated = fields[10] as DateTime;
  }

  @override
  void write(BinaryWriter writer, PulseData obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.timeZone)
      ..writeByte(2)
      ..write(obj.cityName)
      ..writeByte(3)
      ..write(obj.countryName)
      ..writeByte(4)
      ..write(obj.currentWeather)
      ..writeByte(5)
      ..write(obj.localHoliday)
      ..writeByte(6)
      ..write(obj.culturalNote)
      ..writeByte(7)
      ..write(obj.businessHours)
      ..writeByte(8)
      ..write(obj.popularActivity)
      ..writeByte(9)
      ..write(obj.pulseStatement)
      ..writeByte(10)
      ..write(obj.lastUpdated);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PulseDataAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
