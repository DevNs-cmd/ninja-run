import 'package:hive/hive.dart';

part 'game_save_model.g.dart';

@HiveType(typeId: 0)
class GameSaveModel extends HiveObject {
  @HiveField(0)
  int highScore;

  @HiveField(1)
  int totalCoins;

  @HiveField(2)
  int totalGamesPlayed;

  @HiveField(3)
  double totalDistanceTraveled;

  @HiveField(4)
  String selectedCarId;

  @HiveField(5)
  List<String> unlockedCarIds;

  @HiveField(6)
  int dailyStreakDays;

  @HiveField(7)
  String? lastDailyRewardDate;

  @HiveField(8)
  Map<String, dynamic> carUpgrades;

  GameSaveModel({
    this.highScore = 0,
    this.totalCoins = 0,
    this.totalGamesPlayed = 0,
    this.totalDistanceTraveled = 0.0,
    this.selectedCarId = 'neon_blade',
    List<String>? unlockedCarIds,
    this.dailyStreakDays = 0,
    this.lastDailyRewardDate,
    Map<String, dynamic>? carUpgrades,
  })  : unlockedCarIds = unlockedCarIds ?? ['neon_blade'],
        carUpgrades = carUpgrades ?? {};
}
