// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_history.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SessionHistoryAdapter extends TypeAdapter<SessionHistory> {
  @override
  final int typeId = 1;

  @override
  SessionHistory read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SessionHistory(
      idSesi: fields[0] as String,
      idFobia: fields[1] as String,
      levelDimainkan: fields[2] as int,
      waktuMulai: fields[3] as DateTime,
      skorSudsAwal: fields[4] as int,
      skorSudsAkhir: fields[5] as int,
      durasiSesi: fields[6] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SessionHistory obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.idSesi)
      ..writeByte(1)
      ..write(obj.idFobia)
      ..writeByte(2)
      ..write(obj.levelDimainkan)
      ..writeByte(3)
      ..write(obj.waktuMulai)
      ..writeByte(4)
      ..write(obj.skorSudsAwal)
      ..writeByte(5)
      ..write(obj.skorSudsAkhir)
      ..writeByte(6)
      ..write(obj.durasiSesi);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionHistoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
