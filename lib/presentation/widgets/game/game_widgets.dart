import 'package:flutter/material.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';

/// Animated neon progress bar widget
class NeonProgressBar extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final Color color;
  final double height;
  final double width;
  final bool showGlow;

  const NeonProgressBar({
    super.key,
    required this.value,
    this.color = AppColors.neonCyan,
    this.height = 8,
    this.width = double.infinity,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.bgCardGlow,
        borderRadius: BorderRadius.circular(height / 2),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: AnimatedFractionallySizedBox(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.centerLeft,
        widthFactor: value.clamp(0.0, 1.0),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.7), color],
            ),
            borderRadius: BorderRadius.circular(height / 2),
            boxShadow: showGlow
                ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8)]
                : null,
          ),
        ),
      ),
    );
  }
}

/// Hexagonal stat badge for car comparison
class HexStatBadge extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const HexStatBadge({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 64,
          height: 64,
          child: CustomPaint(
            painter: _HexPainter(value: value, color: color),
            child: Center(
              child: Text(
                '${(value * 10).toInt()}',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontSize: 10, letterSpacing: 1)),
      ],
    );
  }
}

class _HexPainter extends CustomPainter {
  final double value;
  final Color color;
  _HexPainter({required this.value, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 - 4;

    // Background hex
    final bgPaint = Paint()
      ..color = AppColors.bgCardGlow
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy), r, bgPaint);

    // Border
    final borderPaint = Paint()
      ..color = color.withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(Offset(cx, cy), r, borderPaint);

    // Fill arc
    final fillPaint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r - 2),
      -1.5708, // -90 degrees
      value * 6.28318,
      true,
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(_) => true;
}

/// Score counter with animated increment
class AnimatedScoreCounter extends StatefulWidget {
  final int score;
  final TextStyle? style;

  const AnimatedScoreCounter({super.key, required this.score, this.style});

  @override
  State<AnimatedScoreCounter> createState() => _AnimatedScoreCounterState();
}

class _AnimatedScoreCounterState extends State<AnimatedScoreCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<int> _anim;
  int _prevScore = 0;

  @override
  void initState() {
    super.initState();
    _prevScore = widget.score;
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _anim = IntTween(begin: _prevScore, end: widget.score).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(AnimatedScoreCounter old) {
    super.didUpdateWidget(old);
    if (old.score != widget.score) {
      _anim = IntTween(begin: _prevScore, end: widget.score).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
      );
      _prevScore = widget.score;
      _ctrl
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Text(
        '${_anim.value}',
        style: widget.style ?? Theme.of(context).textTheme.displaySmall,
      ),
    );
  }
}

/// Neon chip tag
class NeonChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const NeonChip({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: color,
                  fontSize: 12,
                  letterSpacing: 1,
                ),
          ),
        ],
      ),
    );
  }
}
