import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';
import 'package:cyber_drift_racer/game/world/cyber_drift_game.dart';

class Coin extends PositionComponent with CollisionCallbacks, HasGameRef<CyberDriftGame> {
  final double x;
  final double speed;
  double _rotation = 0;

  Coin({required this.x, required this.speed})
      : super(size: Vector2(28, 28), anchor: Anchor.center);

  final Paint _glowPaint = Paint()
    ..color = AppColors.coinGold.withOpacity(0.5)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
  
  final Paint _coinPaint = Paint();
  final Paint _innerPaint = Paint()
    ..color = const Color(0xFFFFE44D)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.5;

  @override
  Future<void> onLoad() async {
    position = Vector2(x, -50);
    add(CircleHitbox());
    _updateShader();
  }

  void _updateShader() {
    final cx = size.x / 2;
    final cy = size.y / 2;
    _coinPaint.shader = const RadialGradient(
      colors: [Color(0xFFFFE44D), Color(0xFFFFD700), Color(0xFFC8A400)],
    ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: cx));
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += speed * dt;
    _rotation += dt * 3;
    if (position.y > (gameRef.size.y + 60)) removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final cx = size.x / 2;
    final cy = size.y / 2;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(_rotation);
    canvas.translate(-cx, -cy);

    canvas.drawCircle(Offset(cx, cy), cx, _glowPaint);
    canvas.drawCircle(Offset(cx, cy), cx * 0.85, _coinPaint);
    canvas.drawCircle(Offset(cx, cy), cx * 0.55, _innerPaint);

    canvas.restore();
  }
}
