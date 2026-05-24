// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phobia_level_progress.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PhobiaLevelProgressAdapter extends TypeAdapter<PhobiaLevelProgress> {
  @override
  final int typeId = 0;

  @override
  PhobiaLevelProgress read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PhobiaLevelProgress(
      idFobia: fields[0] as String,
      levelTerbuka: fields[1] as int,
      totalSesiSelesai: fields[2] as int,
    );
  }

  @override
  void write(BinaryWriter writer, PhobiaLevelProgress obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.idFobia)
      ..writeByte(1)
      ..write(obj.levelTerbuka)
      ..writeByte(2)
      ..write(obj.totalSesiSelesai);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PhobiaLevelProgressAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
