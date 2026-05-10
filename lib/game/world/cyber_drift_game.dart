import 'dart:async';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/input.dart';
import 'package:flame/events.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';

import 'package:cyber_drift_racer/core/constants/app_constants.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';
import 'package:cyber_drift_racer/presentation/providers/game_providers.dart';
import 'package:cyber_drift_racer/game/components/player_car.dart';
import 'package:cyber_drift_racer/game/components/obstacle.dart';
import 'package:cyber_drift_racer/game/components/coin.dart';
import 'package:cyber_drift_racer/game/components/road.dart';
import 'package:cyber_drift_racer/game/components/power_up.dart';
import 'package:cyber_drift_racer/game/effects/exhaust_particle.dart';
import 'package:cyber_drift_racer/game/effects/nitro_trail.dart';

class CyberDriftGame extends FlameGame
    with HasCollisionDetection, DragCallbacks, TapCallbacks {
  // Callback to notify Flutter UI
  final void Function(int score, int coins) onScoreUpdate;
  final void Function() onGameOver;
  final void Function(double nitroCharge) onNitroUpdate;

  CyberDriftGame({
    required this.onScoreUpdate,
    required this.onGameOver,
    required this.onNitroUpdate,
  });

  // Game state
  late PlayerCar _player;
  late Road _road;
  int _score = 0;
  int _coins = 0;
  double _speed = AppConstants.initialSpeed;
  double _distance = 0;
  bool _isRunning = false;
  bool _nitroActive = false;
  double _nitroCharge = 0.0;
  double _nitroCooldown = 0.0;
  double _obstacleTimer = 0;
  double _coinTimer = 0;
  double _powerUpTimer = 0;
  double _shakeTimer = 0;
  double _shakeIntensity = 0;

  // Track state for UI updates
  int _lastScore = -1;
  int _lastCoins = -1;
  double _lastNitroCharge = -1.0;

  // Lane positions (3 lanes)
  static const int laneCount = 3;
  late List<double> laneCenterXs;
  int _currentLane = 1; // middle

  @override
  Color backgroundColor() => AppColors.bgDark;

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Calculate lane centers
    final roadWidth = size.x;
    final laneW = roadWidth / laneCount;
    laneCenterXs = List.generate(
        laneCount, (i) => laneW * i + laneW / 2);

    // Road
    _road = Road()..size = size;
    add(_road);

    // Player car
    _player = PlayerCar(
      initialLaneX: laneCenterXs[_currentLane],
      screenHeight: size.y,
    );
    add(_player);

    _isRunning = true;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (!_isRunning) return;

    // Speed progression
    final effectiveSpeed = _nitroActive
        ? _speed * AppConstants.nitroBoostMultiplier
        : _speed;
    _speed = (_speed + AppConstants.speedIncrement * dt)
        .clamp(AppConstants.initialSpeed, AppConstants.maxSpeed);

    _distance += effectiveSpeed * dt;
    _score = (_distance * AppConstants.scorePerMeter).toInt();

    // Update road scroll speed
    _road.scrollSpeed = effectiveSpeed;

    // Camera shake
    if (_shakeTimer > 0) {
      _shakeTimer -= dt;
      camera.viewfinder.position = Vector2(
        (DateTime.now().microsecond % 10 - 5) * _shakeIntensity,
        (DateTime.now().microsecond % 10 - 5) * _shakeIntensity,
      );
      if (_shakeTimer <= 0) {
        camera.viewfinder.position = Vector2.zero();
      }
    }

    // Nitro intensity
    if (_nitroActive) {
      _shakeIntensity = 0.5;
      _shakeTimer = 0.1;
    }

    // Only update UI if values changed
    if (_lastNitroCharge != _nitroCharge) {
      _lastNitroCharge = _nitroCharge;
      onNitroUpdate(_nitroCharge);
    }

    // Spawn obstacles
    _obstacleTimer -= dt;
    if (_obstacleTimer <= 0) {
      _spawnObstacle();
      _obstacleTimer = AppConstants.obstacleSpawnInterval *
          (1.0 - (_speed / AppConstants.maxSpeed) * 0.4);
    }

    // Spawn coins
    _coinTimer -= dt;
    if (_coinTimer <= 0) {
      _spawnCoin();
      _coinTimer = AppConstants.coinSpawnInterval;
    }

    // Spawn power-ups
    _powerUpTimer -= dt;
    if (_powerUpTimer <= 0) {
      _spawnPowerUp();
      _powerUpTimer = AppConstants.powerUpSpawnInterval;
    }

    // Only update UI if score or coins changed
    if (_lastScore != _score || _lastCoins != _coins) {
      _lastScore = _score;
      _lastCoins = _coins;
      onScoreUpdate(_score, _coins);
    }
  }

  void _spawnObstacle() {
    final lane = (DateTime.now().microsecond % laneCount);
    final x = laneCenterXs[lane];
    add(Obstacle(x: x, speed: _speed));
  }

  void _spawnCoin() {
    for (int i = 0; i < 3; i++) {
      final x = laneCenterXs[i];
      if (DateTime.now().microsecond % 3 == i) {
        add(Coin(x: x, speed: _speed));
      }
    }
  }

  void _spawnPowerUp() {
    final lane = (DateTime.now().microsecond % laneCount);
    add(PowerUp(x: laneCenterXs[lane], speed: _speed));
  }

  void collectCoin() {
    _coins += 1;
    _score += AppConstants.coinValue;
  }

  void collectPowerUp(PowerUpType type) {
    switch (type) {
      case PowerUpType.nitro:
        _nitroCharge = (_nitroCharge + 0.3).clamp(0.0, 1.0);
        break;
      case PowerUpType.shield:
        _player.activateShield();
        break;
      case PowerUpType.magnet:
        _player.activateMagnet();
        break;
    }
  }

  void triggerGameOver() {
    _isRunning = false;
    _shakeIntensity = 8.0;
    _shakeTimer = 0.8;
    _spawnCrashEffect();
    Future.delayed(const Duration(milliseconds: 1000), () {
      onGameOver();
    });
  }

  void _spawnCrashEffect() {
    // Add multiple layers of particles for a "juicy" explosion
    for (int i = 0; i < 3; i++) {
      add(
        ParticleSystemComponent(
          position: _player.position,
          particle: Particle.generate(
            count: 25,
            generator: (j) => AcceleratedParticle(
              acceleration: Vector2(
                (j % 2 == 0 ? 1 : -1) * (100 + j * 12.0),
                (j % 2 == 0 ? 1 : -1) * (100 + j * 12.0),
              ),
              speed: Vector2(
                (j % 2 == 0 ? 1 : -1) * 150.0,
                (j % 2 == 0 ? 1 : -1) * 150.0,
              ),
              child: CircleParticle(
                radius: 1.5 + (i * 1.5),
                paint: Paint()
                  ..color = i == 0 
                      ? AppColors.neonOrange 
                      : i == 1 
                          ? AppColors.neonPink 
                          : Colors.white,
              ),
            ),
          ),
        ),
      );
    }
  }

  void screenShake({double duration = 0.2, double intensity = 3.0}) {
    _shakeTimer = duration;
    _shakeIntensity = intensity;
  }

  void activateNitro() {
    if (_nitroCharge > 0.2 && !_nitroActive && _nitroCooldown <= 0) {
      _nitroActive = true;
      _player.setNitroTrail(true);
    }
  }

  void deactivateNitro() {
    if (_nitroActive) {
      _nitroActive = false;
      _player.setNitroTrail(false);
      _nitroCooldown = AppConstants.nitroCooldown;
      _nitroCharge = 0;
    }
  }

  void moveLaneLeft() {
    if (_currentLane > 0) {
      _currentLane--;
      _player.moveTo(laneCenterXs[_currentLane]);
    }
  }

  void moveLaneRight() {
    if (_currentLane < laneCount - 1) {
      _currentLane++;
      _player.moveTo(laneCenterXs[_currentLane]);
    }
  }

  void pauseGame() {
    pauseEngine();
    _isRunning = false;
  }

  void resumeGame() {
    resumeEngine();
    _isRunning = true;
  }

  int get currentScore => _score;
  int get currentCoins => _coins;
  double get nitroCharge => _nitroCharge;

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    final vel = event.velocity;
    if (vel.x.abs() > vel.y.abs()) {
      if (vel.x < -200) moveLaneLeft();
      if (vel.x > 200) moveLaneRight();
    }
  }
}
