import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class Road extends PositionComponent {
  double scrollSpeed = 200.0;
  double _yOffset = 0;

  static const int _markerCount = 14;
  static const double _markerSpacing = 80.0;
  static const double _markerHeight = 40.0;

  // Cached paints
  final Paint _roadPaint = Paint();
  final Paint _railPaint = Paint()
    ..color = AppColors.neonCyan
    ..style = PaintingStyle.fill
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
  final Paint _edgePaint = Paint()
    ..strokeWidth = 3
    ..style = PaintingStyle.stroke
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
  final Paint _dashPaint = Paint()
    ..color = AppColors.neonCyan.withOpacity(0.4)
    ..strokeWidth = 4
    ..strokeCap = StrokeCap.round
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
  final Paint _dashInnerPaint = Paint()
    ..color = Colors.white.withOpacity(0.8)
    ..strokeWidth = 1.5
    ..strokeCap = StrokeCap.round;
  final Paint _gridPaint = Paint()..strokeWidth = 1.0;

  @override
  Future<void> onLoad() async {
    _setupPaints();
  }

  void _setupPaints() {
    final w = size.x;
    final h = size.y;

    _roadPaint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppColors.roadDark,
        const Color(0xFF0A1020),
      ],
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    _edgePaint.shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppColors.neonCyan.withOpacity(0.0),
        AppColors.neonCyan.withOpacity(0.8),
      ],
    ).createShader(Rect.fromLTWH(0, 0, 4, h));
  }

  @override
  void update(double dt) {
    super.update(dt);
    _yOffset += scrollSpeed * dt;
    if (_yOffset >= _markerSpacing) _yOffset -= _markerSpacing;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    final w = size.x;
    final h = size.y;

    // Road background
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), _roadPaint);

    // Perspective road lines (left/right edges)
    _drawPerspectiveEdges(canvas, w, h);



    // Scrolling Side Rails (Kinetic effect)
    _drawSideRails(canvas, w, h);

    // Scrolling lane markers (High visibility cyber dashes)
    final markerOffset = (_yOffset * 1.5) % _markerSpacing;
    for (int i = -1; i < _markerCount + 1; i++) {
      final y = i * _markerSpacing + markerOffset;
      _drawDash(canvas, w / 3, y, _markerHeight);
      _drawDash(canvas, (w / 3) * 2, y, _markerHeight);
    }

    // Ground grid (cyberpunk perspective)
    _drawGroundGrid(canvas, w, h);
  }

  void _drawSideRails(Canvas canvas, double w, double h) {
    final segmentH = 120.0;
    final spacing = 40.0;
    final railOffset = (_yOffset * 2.5) % (segmentH + spacing);

    for (int i = -1; i < (h / (segmentH + spacing)) + 1; i++) {
      final y = i * (segmentH + spacing) + railOffset;
      // Left rail
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-2, y, 6, segmentH), const Radius.circular(3)), _railPaint);
      // Right rail
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w - 4, y, 6, segmentH), const Radius.circular(3)), _railPaint);
    }
  }

  void _drawPerspectiveEdges(Canvas canvas, double w, double h) {
    canvas.drawLine(const Offset(0, 0), Offset(0, h), _edgePaint);
    canvas.drawLine(Offset(w, 0), Offset(w, h), _edgePaint);
  }

  void _drawDash(Canvas canvas, double x, double y, double dashH) {
    canvas.drawLine(Offset(x, y), Offset(x, y + dashH), _dashPaint);
    canvas.drawLine(Offset(x, y + 2), Offset(x, y + dashH - 2), _dashInnerPaint);
  }

  void _drawGroundGrid(Canvas canvas, double w, double h) {
    // Horizontal scrolling lines (Perspective)
    final gridSpacing = 60.0;
    final gridOffset = (_yOffset * 1.5) % gridSpacing;
    for (int i = -1; i < (h / gridSpacing) + 1; i++) {
      final y = i * gridSpacing + gridOffset;
      final opacity = (y / h).clamp(0.0, 1.0) * 0.15;
      _gridPaint.color = AppColors.neonCyan.withOpacity(opacity);
      canvas.drawLine(Offset(0, y), Offset(w, y), _gridPaint);
    }

    // Vertical static lines
    final vSpacing = w / 6;
    for (int i = 1; i < 6; i++) {
      final x = i * vSpacing;
      _gridPaint.color = AppColors.neonCyan.withOpacity(0.05);
      canvas.drawLine(Offset(x, 0), Offset(x, h), _gridPaint);
    }
  }
}

class _LaneMarker {
  double y;
  _LaneMarker({required this.y});
}
