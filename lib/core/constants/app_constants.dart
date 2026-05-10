enum PowerUpType { nitro, shield, magnet }
enum GameStatus { menu, playing, paused, gameOver }

class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Cyber Drift Racer';
  static const String appVersion = '1.0.0';

  // Hive Boxes
  static const String gameSaveBox = 'game_save';
  static const String settingsBox = 'settings';

  // Game Config
  static const int laneCount = 3;
  static const double laneWidth = 120.0;
  static const double initialSpeed = 450.0;
  static const double maxSpeed = 1600.0;
  static const double speedIncrement = 18.0;
  static const double nitroBoostMultiplier = 2.8;
  static const double nitroDuration = 4.0; // seconds
  static const double nitroCooldown = 6.0; // seconds
  static const int nitroBarSegments = 5;

  // Scoring
  static const int coinValue = 25;
  static const int nitroScoreBonus = 100;
  static const double scorePerMeter = 2.0;

  // Daily Rewards
  static const int dailyRewardBaseCoins = 100;
  static const int dailyStreakBonus = 50; // extra coins per streak day

  // Spawn rates
  static const double obstacleSpawnInterval = 2.5; // seconds
  static const double coinSpawnInterval = 1.2;
  static const double powerUpSpawnInterval = 6.0;

  // Firebase Collections
  static const String leaderboardCollection = 'leaderboard';
  static const String usersCollection = 'users';

  // Ad Unit IDs (replace with real IDs)
  static const String rewardedAdUnit = 'ca-app-pub-3940256099942544/5354046379';

  // Asset paths
  static const String audioPath = 'audio/';
  static const String imagePath = 'images/';

  // Car IDs
  static const List<String> carIds = [
    'neon_blade',
    'cyber_viper',
    'ghost_runner',
    'plasma_storm',
    'void_striker',
  ];
}
