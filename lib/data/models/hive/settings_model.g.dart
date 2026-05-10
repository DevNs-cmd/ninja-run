// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  final int typeId = 1;

  @override
  SettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SettingsModel(
      musicEnabled: fields[0] as bool? ?? true,
      sfxEnabled: fields[1] as bool? ?? true,
      musicVolume: (fields[2] as num?)?.toDouble() ?? 0.7,
      sfxVolume: (fields[3] as num?)?.toDouble() ?? 0.8,
      vibrationEnabled: fields[4] as bool? ?? true,
      notificationsEnabled: fields[5] as bool? ?? true,
      playerName: fields[6] as String? ?? 'Pilot',
    );
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.musicEnabled)
      ..writeByte(1)
      ..write(obj.sfxEnabled)
      ..writeByte(2)
      ..write(obj.musicVolume)
      ..writeByte(3)
      ..write(obj.sfxVolume)
      ..writeByte(4)
      ..write(obj.vibrationEnabled)
      ..writeByte(5)
      ..write(obj.notificationsEnabled)
      ..writeByte(6)
      ..write(obj.playerName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
