// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'jet_lag_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TripAdapter extends TypeAdapter<Trip> {
  @override
  final int typeId = 3;

  @override
  Trip read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Trip()
      ..id = fields[0] as String
      ..name = fields[1] as String
      ..fromTimeZone = fields[2] as String
      ..toTimeZone = fields[3] as String
      ..departureDate = fields[4] as DateTime
      ..returnDate = fields[5] as DateTime?
      ..flightNumber = fields[6] as String?
      ..notes = fields[7] as String?
      ..isRoundTrip = fields[8] as bool
      ..hasStartedPreparation = fields[9] as bool
      ..preparationStartDate = fields[10] as DateTime?
      ..createdAt = fields[11] as DateTime
      ..updatedAt = fields[12] as DateTime;
  }

  @override
  void write(BinaryWriter writer, Trip obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.fromTimeZone)
      ..writeByte(3)
      ..write(obj.toTimeZone)
      ..writeByte(4)
      ..write(obj.departureDate)
      ..writeByte(5)
      ..write(obj.returnDate)
      ..writeByte(6)
      ..write(obj.flightNumber)
      ..writeByte(7)
      ..write(obj.notes)
      ..writeByte(8)
      ..write(obj.isRoundTrip)
      ..writeByte(9)
      ..write(obj.hasStartedPreparation)
      ..writeByte(10)
      ..write(obj.preparationStartDate)
      ..writeByte(11)
      ..write(obj.createdAt)
      ..writeByte(12)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TripAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
