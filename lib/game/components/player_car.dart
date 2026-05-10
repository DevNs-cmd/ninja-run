import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';
import 'package:cyber_drift_racer/game/world/cyber_drift_game.dart';
import 'coin.dart';
import 'obstacle.dart';
import 'power_up.dart';

class PlayerCar extends PositionComponent with CollisionCallbacks, HasGameRef<CyberDriftGame> {
  final double initialLaneX;
  final double screenHeight;

  bool _shieldActive = false;
  bool _magnetActive = false;
  bool _nitroTrail = false;
  double _targetX = 0;
  double _shieldTimer = 0;
  double _magnetTimer = 0;

  static const double _laneChangeSpeed = 1100.0;
  static const double _carWidth = 56.0;
  static const double _carHeight = 100.0;
  static const double _maxTilt = 0.12; // rad

  PlayerCar({
    required this.initialLaneX,
    required this.screenHeight,
  }) : super(
          size: Vector2(_carWidth, _carHeight),
          anchor: Anchor.center,
        );

  // Cached paints for performance
  final Paint _carGlowPaint = Paint()
    ..color = AppColors.neonCyan.withOpacity(0.2)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
  final Paint _bodyPaint = Paint();
  final Paint _accentPaint = Paint()
    ..color = AppColors.neonCyan
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.5
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
  final Paint _windowPaint = Paint();
  final Paint _detailPaint = Paint()..color = AppColors.neonCyan.withOpacity(0.4);
  final Paint _lightPaint = Paint()
    ..color = AppColors.neonCyan
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
  final Paint _whiteLightPaint = Paint()..color = Colors.white;
  final Paint _tailPaint = Paint()
    ..color = AppColors.neonPink
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
  final Paint _wheelPaint = Paint()..color = const Color(0xFF080808);
  final Paint _wheelRimPaint = Paint()
    ..color = AppColors.neonCyan
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
  final Paint _wheelGlowPaint = Paint()
    ..color = AppColors.neonCyan.withOpacity(0.2)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

  final Paint _shieldFillPaint = Paint()
    ..color = AppColors.neonGreen.withOpacity(0.3)
    ..style = PaintingStyle.fill;
  final Paint _shieldBorderPaint = Paint()
    ..color = AppColors.neonGreen
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
  
  final Paint _nitroTrailPaint = Paint()
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

  late Path _carBodyPath;

  @override
  Future<void> onLoad() async {
    position = Vector2(initialLaneX, screenHeight * 0.78);
    _targetX = initialLaneX;
    add(RectangleHitbox());
    _setupPaints();
    _setupPaths();
  }

  void _setupPaths() {
    final w = size.x;
    final h = size.y;

    _carBodyPath = Path()
      ..moveTo(w * 0.1, h * 0.95)
      ..lineTo(w * 0.05, h * 0.6)
      ..lineTo(w * 0.12, h * 0.35)
      ..lineTo(w * 0.25, h * 0.02)
      ..lineTo(w * 0.75, h * 0.02)
      ..lineTo(w * 0.88, h * 0.35)
      ..lineTo(w * 0.95, h * 0.6)
      ..lineTo(w * 0.9, h * 0.95)
      ..close();
  }

  void _setupPaints() {
    final w = size.x;
    final h = size.y;

    _bodyPaint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [AppColors.bgCardGlow, AppColors.bgDark],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    _windowPaint.shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.neonPurple, AppColors.neonCyan.withOpacity(0.5)],
    ).createShader(Rect.fromLTWH(w * 0.2, h * 0.15, w * 0.6, h * 0.3));

    _nitroTrailPaint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppColors.nitroBlueLight.withOpacity(0.0),
        AppColors.neonCyan.withOpacity(0.6),
        AppColors.neonPurple.withOpacity(0.8),
      ],
    ).createShader(Rect.fromLTWH(w * 0.2, h, w * 0.6, 60));
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Smooth lane movement
    // Smooth lane movement with tilt
    final dx = _targetX - position.x;
    if (dx.abs() > 1) {
      position.x += dx.sign * _laneChangeSpeed * dt;
      angle = (dx.sign * _maxTilt).clamp(-_maxTilt, _maxTilt);
      if ((dx.sign * (_targetX - position.x)) < 0) {
        position.x = _targetX;
        angle = 0;
      }
    } else {
      angle = 0;
    }

    // Power-up timers
    if (_shieldActive) {
      _shieldTimer -= dt;
      if (_shieldTimer <= 0) _shieldActive = false;
    }
    if (_magnetActive) {
      _magnetTimer -= dt;
      if (_magnetTimer <= 0) _magnetActive = false;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    _drawCar(canvas);
    if (_shieldActive) _drawShield(canvas);
    if (_nitroTrail) _drawNitroTrail(canvas);
  }

  void _drawCar(Canvas canvas) {
    final w = size.x;
    final h = size.y;

    // Outer glow for the whole car
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, h), const Radius.circular(10)), _carGlowPaint);

    // Dynamic Body shape (more aerodynamic)
    canvas.drawPath(_carBodyPath, _bodyPaint);
    canvas.drawPath(_carBodyPath, _accentPaint);

    // Windshield (Cyber-style glass)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.2, h * 0.15, w * 0.6, h * 0.3),
        const Radius.circular(8),
      ),
      _windowPaint,
    );

    // Engine vents / Details
    canvas.drawRect(Rect.fromLTWH(w * 0.4, h * 0.05, w * 0.2, h * 0.08), _detailPaint);

    // Headlights (High intensity)
    canvas.drawCircle(Offset(w * 0.25, h * 0.08), 6, _lightPaint);
    canvas.drawCircle(Offset(w * 0.75, h * 0.08), 6, _lightPaint);
    canvas.drawCircle(Offset(w * 0.25, h * 0.08), 3, _whiteLightPaint);
    canvas.drawCircle(Offset(w * 0.75, h * 0.08), 3, _whiteLightPaint);

    // Tail lights (Pulse effect simplified)
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.15, h * 0.88, w * 0.2, 8), const Radius.circular(2)), _tailPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.65, h * 0.88, w * 0.2, 8), const Radius.circular(2)), _tailPaint);

    // Wheels (Spinning effect implied by blur)
    for (final pos in [
      Offset(w * 0.08, h * 0.22),
      Offset(w * 0.92, h * 0.22),
      Offset(w * 0.08, h * 0.82),
      Offset(w * 0.92, h * 0.82),
    ]) {
      canvas.drawCircle(pos, 12, _wheelPaint);
      canvas.drawCircle(pos, 12, _wheelRimPaint);
      // Rim glow
      canvas.drawCircle(pos, 13, _wheelGlowPaint);
    }
  }

  void _drawShield(Canvas canvas) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y / 2),
        width: size.x + 20,
        height: size.y + 20,
      ),
      _shieldFillPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y / 2),
        width: size.x + 20,
        height: size.y + 20,
      ),
      _shieldBorderPaint,
    );
  }

  void _drawNitroTrail(Canvas canvas) {
    canvas.drawRect(
      Rect.fromLTWH(size.x * 0.22, size.y, size.x * 0.56 * 0.4, 60),
      _nitroTrailPaint,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.x * 0.58, size.y, size.x * 0.56 * 0.4, 60),
      _nitroTrailPaint,
    );
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is Obstacle) {
      if (_shieldActive) {
        other.removeFromParent();
        _shieldActive = false;
        (gameRef as CyberDriftGame).screenShake(intensity: 5.0, duration: 0.3);
      } else {
        (gameRef as CyberDriftGame).triggerGameOver();
      }
    } else if (other is Coin) {
      other.removeFromParent();
      (gameRef as CyberDriftGame).collectCoin();
      (gameRef as CyberDriftGame).screenShake(intensity: 1.5, duration: 0.1);
    } else if (other is PowerUp) {
      other.removeFromParent();
      (gameRef as CyberDriftGame).collectPowerUp(other.type);
      (gameRef as CyberDriftGame).screenShake(intensity: 2.0, duration: 0.15);
    }
  }

  void moveTo(double x) => _targetX = x;

  void activateShield() {
    _shieldActive = true;
    _shieldTimer = 5.0;
  }

  void activateMagnet() {
    _magnetActive = true;
    _magnetTimer = 6.0;
  }

  void setNitroTrail(bool active) => _nitroTrail = active;

  bool get isMagnetActive => _magnetActive;
}
