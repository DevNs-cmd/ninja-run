import 'package:hive/hive.dart';

part 'settings_model.g.dart';

@HiveType(typeId: 1)
class SettingsModel extends HiveObject {
  @HiveField(0)
  bool musicEnabled;

  @HiveField(1)
  bool sfxEnabled;

  @HiveField(2)
  double musicVolume;

  @HiveField(3)
  double sfxVolume;

  @HiveField(4)
  bool vibrationEnabled;

  @HiveField(5)
  bool notificationsEnabled;

  @HiveField(6)
  String playerName;

  SettingsModel({
    this.musicEnabled = true,
    this.sfxEnabled = true,
    this.musicVolume = 0.7,
    this.sfxVolume = 0.8,
    this.vibrationEnabled = true,
    this.notificationsEnabled = true,
    this.playerName = 'Pilot',
  });
}
