import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';
import 'package:cyber_drift_racer/game/world/cyber_drift_game.dart';

class Obstacle extends PositionComponent with CollisionCallbacks, HasGameRef<CyberDriftGame> {
  final double x;
  final double speed;

  Obstacle({required this.x, required this.speed})
      : super(
          size: Vector2(50, 80),
          anchor: Anchor.center,
        );

  final Paint _bodyPaint = Paint()..color = AppColors.dangerRed;
  final Paint _glowPaint = Paint()
    ..color = AppColors.dangerRed.withOpacity(0.35)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
  final Paint _winPaint = Paint()..color = const Color(0xFF200000);
  final Paint _lightPaint = Paint()
    ..color = AppColors.neonOrange
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

  late Path _obstaclePath;

  @override
  Future<void> onLoad() async {
    position = Vector2(x, -100);
    add(RectangleHitbox());
    _setupPath();
  }

  void _setupPath() {
    final w = size.x;
    final h = size.y;
    _obstaclePath = Path()
      ..moveTo(w * 0.15, 0)
      ..lineTo(w * 0.85, 0)
      ..lineTo(w * 0.95, h * 0.35)
      ..lineTo(w * 0.85, h)
      ..lineTo(w * 0.15, h)
      ..lineTo(w * 0.05, h * 0.35)
      ..close();
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += speed * dt;
    if (position.y > (gameRef.size.y + 100)) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = size.x;
    final h = size.y;

    canvas.drawPath(_obstaclePath, _glowPaint);
    canvas.drawPath(_obstaclePath, _bodyPaint);

    // Window
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.55, w * 0.56, h * 0.28),
        const Radius.circular(4),
      ),
      _winPaint,
    );

    // Headlights (facing down — enemy car)
    canvas.drawCircle(Offset(w * 0.25, h * 0.92), 5, _lightPaint);
    canvas.drawCircle(Offset(w * 0.75, h * 0.92), 5, _lightPaint);
  }
}
