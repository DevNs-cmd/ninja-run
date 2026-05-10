import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:cyber_drift_racer/data/models/hive/game_save_model.dart';
import 'package:cyber_drift_racer/data/models/hive/settings_model.dart';
import 'package:cyber_drift_racer/core/constants/app_constants.dart';

// ─── Game Save Provider ──────────────────────────────────────────────────────

class GameSaveNotifier extends StateNotifier<GameSaveModel> {
  GameSaveNotifier() : super(_loadSave());

  static GameSaveModel _loadSave() {
    final box = Hive.box<GameSaveModel>(AppConstants.gameSaveBox);
    return box.get('save') ?? GameSaveModel();
  }

  Future<void> _persist() async {
    final box = Hive.box<GameSaveModel>(AppConstants.gameSaveBox);
    await box.put('save', state);
  }

  Future<void> updateHighScore(int score) async {
    if (score > state.highScore) {
      state = GameSaveModel(
        highScore: score,
        totalCoins: state.totalCoins,
        totalGamesPlayed: state.totalGamesPlayed,
        totalDistanceTraveled: state.totalDistanceTraveled,
        selectedCarId: state.selectedCarId,
        unlockedCarIds: state.unlockedCarIds,
        dailyStreakDays: state.dailyStreakDays,
        lastDailyRewardDate: state.lastDailyRewardDate,
        carUpgrades: state.carUpgrades,
      );
      await _persist();
    }
  }

  Future<void> addCoins(int coins) async {
    state = GameSaveModel(
      highScore: state.highScore,
      totalCoins: state.totalCoins + coins,
      totalGamesPlayed: state.totalGamesPlayed,
      totalDistanceTraveled: state.totalDistanceTraveled,
      selectedCarId: state.selectedCarId,
      unlockedCarIds: state.unlockedCarIds,
      dailyStreakDays: state.dailyStreakDays,
      lastDailyRewardDate: state.lastDailyRewardDate,
      carUpgrades: state.carUpgrades,
    );
    await _persist();
  }

  Future<bool> spendCoins(int amount) async {
    if (state.totalCoins < amount) return false;
    state = GameSaveModel(
      highScore: state.highScore,
      totalCoins: state.totalCoins - amount,
      totalGamesPlayed: state.totalGamesPlayed,
      totalDistanceTraveled: state.totalDistanceTraveled,
      selectedCarId: state.selectedCarId,
      unlockedCarIds: state.unlockedCarIds,
      dailyStreakDays: state.dailyStreakDays,
      lastDailyRewardDate: state.lastDailyRewardDate,
      carUpgrades: state.carUpgrades,
    );
    await _persist();
    return true;
  }

  Future<void> unlockCar(String carId) async {
    if (!state.unlockedCarIds.contains(carId)) {
      final updated = List<String>.from(state.unlockedCarIds)..add(carId);
      state = GameSaveModel(
        highScore: state.highScore,
        totalCoins: state.totalCoins,
        totalGamesPlayed: state.totalGamesPlayed,
        totalDistanceTraveled: state.totalDistanceTraveled,
        selectedCarId: state.selectedCarId,
        unlockedCarIds: updated,
        dailyStreakDays: state.dailyStreakDays,
        lastDailyRewardDate: state.lastDailyRewardDate,
        carUpgrades: state.carUpgrades,
      );
      await _persist();
    }
  }

  Future<void> selectCar(String carId) async {
    state = GameSaveModel(
      highScore: state.highScore,
      totalCoins: state.totalCoins,
      totalGamesPlayed: state.totalGamesPlayed,
      totalDistanceTraveled: state.totalDistanceTraveled,
      selectedCarId: carId,
      unlockedCarIds: state.unlockedCarIds,
      dailyStreakDays: state.dailyStreakDays,
      lastDailyRewardDate: state.lastDailyRewardDate,
      carUpgrades: state.carUpgrades,
    );
    await _persist();
  }

  Future<void> incrementGamesPlayed() async {
    state = GameSaveModel(
      highScore: state.highScore,
      totalCoins: state.totalCoins,
      totalGamesPlayed: state.totalGamesPlayed + 1,
      totalDistanceTraveled: state.totalDistanceTraveled,
      selectedCarId: state.selectedCarId,
      unlockedCarIds: state.unlockedCarIds,
      dailyStreakDays: state.dailyStreakDays,
      lastDailyRewardDate: state.lastDailyRewardDate,
      carUpgrades: state.carUpgrades,
    );
    await _persist();
  }

  Future<int?> claimDailyReward() async {
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';

    if (state.lastDailyRewardDate == today) return null; // Already claimed

    final yesterday = now.subtract(const Duration(days: 1));
    final yStr = '${yesterday.year}-${yesterday.month}-${yesterday.day}';
    final isStreak = state.lastDailyRewardDate == yStr;
    final newStreak = isStreak ? state.dailyStreakDays + 1 : 1;

    final reward = AppConstants.dailyRewardBaseCoins +
        (newStreak * AppConstants.dailyStreakBonus);

    state = GameSaveModel(
      highScore: state.highScore,
      totalCoins: state.totalCoins + reward,
      totalGamesPlayed: state.totalGamesPlayed,
      totalDistanceTraveled: state.totalDistanceTraveled,
      selectedCarId: state.selectedCarId,
      unlockedCarIds: state.unlockedCarIds,
      dailyStreakDays: newStreak,
      lastDailyRewardDate: today,
      carUpgrades: state.carUpgrades,
    );
    await _persist();
    return reward;
  }
}

final gameSaveProvider =
    StateNotifierProvider<GameSaveNotifier, GameSaveModel>(
  (ref) => GameSaveNotifier(),
);

// ─── Settings Provider ───────────────────────────────────────────────────────

class SettingsNotifier extends StateNotifier<SettingsModel> {
  SettingsNotifier() : super(_loadSettings());

  static SettingsModel _loadSettings() {
    final box = Hive.box<SettingsModel>(AppConstants.settingsBox);
    return box.get('settings') ?? SettingsModel();
  }

  Future<void> _persist() async {
    final box = Hive.box<SettingsModel>(AppConstants.settingsBox);
    await box.put('settings', state);
  }

  Future<void> toggleMusic() async {
    state = SettingsModel(
      musicEnabled: !state.musicEnabled,
      sfxEnabled: state.sfxEnabled,
      musicVolume: state.musicVolume,
      sfxVolume: state.sfxVolume,
      vibrationEnabled: state.vibrationEnabled,
      notificationsEnabled: state.notificationsEnabled,
      playerName: state.playerName,
    );
    await _persist();
  }

  Future<void> toggleSfx() async {
    state = SettingsModel(
      musicEnabled: state.musicEnabled,
      sfxEnabled: !state.sfxEnabled,
      musicVolume: state.musicVolume,
      sfxVolume: state.sfxVolume,
      vibrationEnabled: state.vibrationEnabled,
      notificationsEnabled: state.notificationsEnabled,
      playerName: state.playerName,
    );
    await _persist();
  }

  Future<void> setMusicVolume(double v) async {
    state = SettingsModel(
      musicEnabled: state.musicEnabled,
      sfxEnabled: state.sfxEnabled,
      musicVolume: v,
      sfxVolume: state.sfxVolume,
      vibrationEnabled: state.vibrationEnabled,
      notificationsEnabled: state.notificationsEnabled,
      playerName: state.playerName,
    );
    await _persist();
  }

  Future<void> setSfxVolume(double v) async {
    state = SettingsModel(
      musicEnabled: state.musicEnabled,
      sfxEnabled: state.sfxEnabled,
      musicVolume: state.musicVolume,
      sfxVolume: v,
      vibrationEnabled: state.vibrationEnabled,
      notificationsEnabled: state.notificationsEnabled,
      playerName: state.playerName,
    );
    await _persist();
  }

  Future<void> setPlayerName(String name) async {
    state = SettingsModel(
      musicEnabled: state.musicEnabled,
      sfxEnabled: state.sfxEnabled,
      musicVolume: state.musicVolume,
      sfxVolume: state.sfxVolume,
      vibrationEnabled: state.vibrationEnabled,
      notificationsEnabled: state.notificationsEnabled,
      playerName: name,
    );
    await _persist();
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsModel>(
  (ref) => SettingsNotifier(),
);

// ─── Game State Provider (in-session) ───────────────────────────────────────

class GameStateNotifier extends StateNotifier<GameSessionState> {
  GameStateNotifier() : super(GameSessionState.initial());

  void startGame() {
    state = GameSessionState.initial().copyWith(status: GameStatus.playing);
  }

  void pauseGame() {
    state = state.copyWith(status: GameStatus.paused);
  }

  void resumeGame() {
    state = state.copyWith(status: GameStatus.playing);
  }

  void endGame() {
    state = state.copyWith(status: GameStatus.gameOver);
  }

  void updateScore(int score) {
    state = state.copyWith(score: score);
  }

  void addCoins(int coins) {
    state = state.copyWith(sessionCoins: state.sessionCoins + coins);
  }

  void activateNitro() {
    state = state.copyWith(isNitroActive: true);
  }

  void deactivateNitro() {
    state = state.copyWith(isNitroActive: false);
  }

  void setNitroCharge(double charge) {
    state = state.copyWith(nitroCharge: charge.clamp(0.0, 1.0));
  }

  void setSpeed(double speed) {
    state = state.copyWith(currentSpeed: speed);
  }

  void setDistance(double distance) {
    state = state.copyWith(distanceTraveled: distance);
  }
}

class GameSessionState {
  final GameStatus status;
  final int score;
  final int sessionCoins;
  final bool isNitroActive;
  final double nitroCharge;
  final double currentSpeed;
  final double distanceTraveled;

  const GameSessionState({
    required this.status,
    required this.score,
    required this.sessionCoins,
    required this.isNitroActive,
    required this.nitroCharge,
    required this.currentSpeed,
    required this.distanceTraveled,
  });

  factory GameSessionState.initial() => const GameSessionState(
        status: GameStatus.menu,
        score: 0,
        sessionCoins: 0,
        isNitroActive: false,
        nitroCharge: 0.0,
        currentSpeed: 0.0,
        distanceTraveled: 0.0,
      );

  GameSessionState copyWith({
    GameStatus? status,
    int? score,
    int? sessionCoins,
    bool? isNitroActive,
    double? nitroCharge,
    double? currentSpeed,
    double? distanceTraveled,
  }) {
    return GameSessionState(
      status: status ?? this.status,
      score: score ?? this.score,
      sessionCoins: sessionCoins ?? this.sessionCoins,
      isNitroActive: isNitroActive ?? this.isNitroActive,
      nitroCharge: nitroCharge ?? this.nitroCharge,
      currentSpeed: currentSpeed ?? this.currentSpeed,
      distanceTraveled: distanceTraveled ?? this.distanceTraveled,
    );
  }
}

final gameStateProvider =
    StateNotifierProvider<GameStateNotifier, GameSessionState>(
  (ref) => GameStateNotifier(),
);
