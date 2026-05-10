// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_save_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GameSaveModelAdapter extends TypeAdapter<GameSaveModel> {
  @override
  final int typeId = 0;

  @override
  GameSaveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GameSaveModel(
      highScore: (fields[0] as num?)?.toInt() ?? 0,
      totalCoins: (fields[1] as num?)?.toInt() ?? 0,
      totalGamesPlayed: (fields[2] as num?)?.toInt() ?? 0,
      totalDistanceTraveled: (fields[3] as num?)?.toDouble() ?? 0.0,
      selectedCarId: fields[4] as String? ?? 'neon_blade',
      unlockedCarIds: (fields[5] as List?)?.cast<String>(),
      dailyStreakDays: (fields[6] as num?)?.toInt() ?? 0,
      lastDailyRewardDate: fields[7] as String?,
      carUpgrades: (fields[8] as Map?)?.cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, GameSaveModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.highScore)
      ..writeByte(1)
      ..write(obj.totalCoins)
      ..writeByte(2)
      ..write(obj.totalGamesPlayed)
      ..writeByte(3)
      ..write(obj.totalDistanceTraveled)
      ..writeByte(4)
      ..write(obj.selectedCarId)
      ..writeByte(5)
      ..write(obj.unlockedCarIds)
      ..writeByte(6)
      ..write(obj.dailyStreakDays)
      ..writeByte(7)
      ..write(obj.lastDailyRewardDate)
      ..writeByte(8)
      ..write(obj.carUpgrades);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameSaveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
