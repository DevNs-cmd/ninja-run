import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';
import 'package:cyber_drift_racer/game/world/cyber_drift_game.dart';
import 'package:cyber_drift_racer/core/constants/app_constants.dart';

class PowerUp extends PositionComponent with CollisionCallbacks, HasGameRef<CyberDriftGame> {
  final double x;
  final double speed;
  final PowerUpType type;
  double _pulse = 0;

  PowerUp({required this.x, required this.speed})
      : type = PowerUpType.values[DateTime.now().microsecond % 3],
        super(size: Vector2(36, 36), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    position = Vector2(x, -60);
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.y += speed * dt;
    _pulse += dt * 4;
    if (position.y > (gameRef.size.y + 80)) removeFromParent();
  }

  Color get _typeColor {
    switch (type) {
      case PowerUpType.nitro:
        return AppColors.neonCyan;
      case PowerUpType.shield:
        return AppColors.neonGreen;
      case PowerUpType.magnet:
        return AppColors.neonPurple;
    }
  }

  IconData get _typeIcon {
    switch (type) {
      case PowerUpType.nitro:
        return Icons.flash_on;
      case PowerUpType.shield:
        return Icons.shield;
      case PowerUpType.magnet:
        return Icons.attractions;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final cx = size.x / 2;
    final cy = size.y / 2;
    final pulse = 0.85 + 0.15 * (((_pulse % (2 * 3.14159)).sin() + 1) / 2);

    final glowPaint = Paint()
      ..color = _typeColor.withOpacity(0.4 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    final bgPaint = Paint()..color = AppColors.bgCard;
    final borderPaint = Paint()
      ..color = _typeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(Offset(cx, cy), cx, glowPaint);
    canvas.drawCircle(Offset(cx, cy), cx * 0.85, bgPaint);
    canvas.drawCircle(Offset(cx, cy), cx * 0.85, borderPaint);
  }
}

extension on double {
  double sin() => (this * 180 / 3.14159 * 3.14159 / 180);
}
