import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';
import 'package:cyber_drift_racer/presentation/providers/game_providers.dart';
import 'package:cyber_drift_racer/presentation/screens/game/game_screen.dart';
import 'package:cyber_drift_racer/presentation/screens/garage/garage_screen.dart';
import 'package:cyber_drift_racer/presentation/screens/leaderboard/leaderboard_screen.dart';
import 'package:cyber_drift_racer/presentation/screens/settings/settings_screen.dart';
import 'package:cyber_drift_racer/presentation/screens/rewards/daily_reward_screen.dart';
import 'package:cyber_drift_racer/presentation/widgets/common/neon_button.dart';
import 'package:cyber_drift_racer/presentation/widgets/common/cyber_card.dart';

class MainMenuScreen extends ConsumerStatefulWidget {
  const MainMenuScreen({super.key});

  @override
  ConsumerState<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends ConsumerState<MainMenuScreen>
    with TickerProviderStateMixin {
  late AnimationController _bgController;
  late AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    // Check daily reward
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkDailyReward());
  }

  void _checkDailyReward() async {
    final save = ref.read(gameSaveProvider);
    final now = DateTime.now();
    final today = '${now.year}-${now.month}-${now.day}';
    if (save.lastDailyRewardDate != today) {
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const DailyRewardScreen()),
        );
      }
    }
  }

  @override
  void dispose() {
    _bgController.dispose();
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final save = ref.watch(gameSaveProvider);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          // Animated background
          _AnimatedBackground(controller: _bgController),
          // Scan line effect
          _ScanLineEffect(controller: _scanController, height: size.height),
          // Main content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                // Header stats bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _StatChip(
                        icon: Icons.emoji_events_rounded,
                        label: '${save.highScore}',
                        color: AppColors.neonYellow,
                      ),
                      _StatChip(
                        icon: Icons.monetization_on_rounded,
                        label: '${save.totalCoins}',
                        color: AppColors.coinGold,
                      ),
                    ],
                  ).animate().fadeIn(duration: 500.ms),
                ),
                const SizedBox(height: 32),
                // Game logo
                _GameLogo().animate().fadeIn(duration: 600.ms, delay: 100.ms),
                const SizedBox(height: 40),
                // Animated car preview
                _CarPreview(carId: save.selectedCarId)
                    .animate()
                    .fadeIn(duration: 700.ms, delay: 200.ms),
                const Spacer(),
                // Main menu buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      NeonButton(
                        label: 'START RACE',
                        icon: Icons.play_arrow_rounded,
                        onPressed: () => _startGame(context),
                        primary: true,
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.5),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: NeonButton(
                              label: 'GARAGE',
                              icon: Icons.directions_car_rounded,
                              onPressed: () => _navigateTo(
                                  context, const GarageScreen()),
                              color: AppColors.neonPurple,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: NeonButton(
                              label: 'RANKS',
                              icon: Icons.leaderboard_rounded,
                              onPressed: () => _navigateTo(
                                  context, const LeaderboardScreen()),
                              color: AppColors.neonPink,
                            ),
                          ),
                        ],
                      ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.5),
                      const SizedBox(height: 12),
                      NeonButton(
                        label: 'SETTINGS',
                        icon: Icons.settings_rounded,
                        onPressed: () =>
                            _navigateTo(context, const SettingsScreen()),
                        color: AppColors.textSecondary,
                        outlined: true,
                      ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.5),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _startGame(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const GameScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }
}

class _GameLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.neonCyan, AppColors.neonPurple],
          ).createShader(bounds),
          child: Text(
            'CYBER DRIFT',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontSize: 38,
                  letterSpacing: 4,
                  color: Colors.white,
                ),
            textAlign: TextAlign.center,
          ),
        ),
        Text(
          'R A C E R',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: AppColors.neonPurple,
                letterSpacing: 12,
                fontSize: 22,
              ),
        ),
      ],
    );
  }
}

class _CarPreview extends StatefulWidget {
  final String carId;
  const _CarPreview({required this.carId});

  @override
  State<_CarPreview> createState() => _CarPreviewState();
}

class _CarPreviewState extends State<_CarPreview>
    with SingleTickerProviderStateMixin {
  late AnimationController _hover;

  @override
  void initState() {
    super.initState();
    _hover = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _hover.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _hover,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, -8 * _hover.value),
        child: child,
      ),
      child: SizedBox(
        height: 140,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Glow under car
            Container(
              width: 160,
              height: 20,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: AppColors.neonCyan.withOpacity(0.4),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
            ),
            // Car icon (replace with actual sprite)
            CustomPaint(
              size: const Size(120, 100),
              painter: _CarPainter(carId: widget.carId),
            ),
          ],
        ),
      ),
    );
  }
}

class _CarPainter extends CustomPainter {
  final String carId;
  _CarPainter({required this.carId});

  @override
  void paint(Canvas canvas, Size size) {
    final bodyPaint = Paint()
      ..color = AppColors.neonCyan
      ..style = PaintingStyle.fill;
    final glowPaint = Paint()
      ..color = AppColors.neonCyan.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    final accentPaint = Paint()
      ..color = AppColors.neonPurple
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;

    // Car body glow
    final bodyPath = Path()
      ..moveTo(cx - 28, cy + 30)
      ..lineTo(cx - 32, cy)
      ..lineTo(cx - 20, cy - 28)
      ..lineTo(cx - 10, cy - 35)
      ..lineTo(cx + 10, cy - 35)
      ..lineTo(cx + 20, cy - 28)
      ..lineTo(cx + 32, cy)
      ..lineTo(cx + 28, cy + 30)
      ..close();

    canvas.drawPath(bodyPath, glowPaint);
    canvas.drawPath(bodyPath, bodyPaint);

    // Windows
    final windowPaint = Paint()
      ..color = AppColors.neonPurple.withOpacity(0.8)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy - 18), width: 36, height: 20),
        const Radius.circular(4),
      ),
      windowPaint,
    );

    // Headlights
    final lightPaint = Paint()
      ..color = AppColors.neonYellow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset(cx - 18, cy - 34), 5, lightPaint);
    canvas.drawCircle(Offset(cx + 18, cy - 34), 5, lightPaint);

    // Wheels
    final wheelPaint = Paint()..color = AppColors.bgCard;
    final wheelAccent = Paint()
      ..color = AppColors.neonCyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final pos in [
      Offset(cx - 30, cy + 20),
      Offset(cx + 30, cy + 20),
      Offset(cx - 30, cy - 5),
      Offset(cx + 30, cy - 5),
    ]) {
      canvas.drawCircle(pos, 10, wheelPaint);
      canvas.drawCircle(pos, 10, wheelAccent);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.4)),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.15), blurRadius: 12),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _AnimatedBackground extends StatelessWidget {
  final AnimationController controller;
  const _AnimatedBackground({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) => CustomPaint(
        size: Size.infinite,
        painter: _BgPainter(controller.value),
      ),
    );
  }
}

class _BgPainter extends CustomPainter {
  final double t;
  _BgPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    // Gradient background
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF040B18), Color(0xFF020812)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Animated particles
    final paint = Paint()..style = PaintingStyle.fill;
    for (int i = 0; i < 20; i++) {
      final x = (size.width * ((i * 0.137 + t * 0.3) % 1.0));
      final y = (size.height * ((i * 0.247 + t * 0.15) % 1.0));
      final opacity = 0.02 + 0.04 * ((i % 3) / 3.0);
      paint.color = AppColors.neonCyan.withOpacity(opacity);
      canvas.drawCircle(Offset(x, y), 1.5, paint);
    }
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
}

class _ScanLineEffect extends StatelessWidget {
  final AnimationController controller;
  final double height;

  const _ScanLineEffect({required this.controller, required this.height});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) => Positioned(
        top: controller.value * height,
        left: 0,
        right: 0,
        child: Container(
          height: 2,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                AppColors.neonCyan.withOpacity(0.06),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
