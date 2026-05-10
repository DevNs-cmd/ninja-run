import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';
import 'package:cyber_drift_racer/data/models/car_model.dart';
import 'package:cyber_drift_racer/presentation/providers/game_providers.dart';
import 'package:cyber_drift_racer/presentation/widgets/common/neon_button.dart';
import 'package:cyber_drift_racer/presentation/widgets/common/cyber_card.dart';

class GarageScreen extends ConsumerStatefulWidget {
  const GarageScreen({super.key});

  @override
  ConsumerState<GarageScreen> createState() => _GarageScreenState();
}

class _GarageScreenState extends ConsumerState<GarageScreen>
    with TickerProviderStateMixin {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    final save = ref.read(gameSaveProvider);
    _currentIndex = CarRepository.allCars
        .indexWhere((c) => c.id == save.selectedCarId);
    if (_currentIndex < 0) _currentIndex = 0;
    _pageController = PageController(
      initialPage: _currentIndex,
      viewportFraction: 0.75,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final save = ref.watch(gameSaveProvider);
    final car = CarRepository.allCars[_currentIndex];
    final isUnlocked = save.unlockedCarIds.contains(car.id);
    final isSelected = save.selectedCarId == car.id;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: Text('GARAGE',
            style: Theme.of(context).textTheme.headlineLarge),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.neonCyan),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.monetization_on_rounded,
                    color: AppColors.coinGold, size: 18),
                const SizedBox(width: 4),
                Text('${save.totalCoins}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.coinGold,
                        )),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // Car carousel
          SizedBox(
            height: 220,
            child: PageView.builder(
              controller: _pageController,
              itemCount: CarRepository.allCars.length,
              onPageChanged: (i) => setState(() => _currentIndex = i),
              itemBuilder: (_, i) {
                final c = CarRepository.allCars[i];
                final unlocked = save.unlockedCarIds.contains(c.id);
                final selected = save.selectedCarId == c.id;
                return _CarCard(
                  car: c,
                  isActive: i == _currentIndex,
                  isUnlocked: unlocked,
                  isSelected: selected,
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          // Car name
          Text(
            car.name,
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: car.primaryColor,
                ),
          ).animate(key: ValueKey(_currentIndex)).fadeIn().slideY(begin: 0.2),
          const SizedBox(height: 4),
          Text(
            car.description,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ).animate(key: ValueKey('desc$_currentIndex')).fadeIn(),
          const SizedBox(height: 24),
          // Stats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                _StatBar('SPEED', car.speed, AppColors.neonCyan),
                const SizedBox(height: 10),
                _StatBar('HANDLING', car.handling, AppColors.neonGreen),
                const SizedBox(height: 10),
                _StatBar('NITRO', car.nitroCapacity, AppColors.neonPurple),
              ],
            ).animate(key: ValueKey('stats$_currentIndex')).fadeIn(),
          ),
          const Spacer(),
          // Action button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: isSelected
                ? CyberCard(
                    borderColor: AppColors.neonGreen,
                    glowing: true,
                    child: Center(
                      child: Text(
                        '✓  SELECTED',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppColors.neonGreen,
                              letterSpacing: 2,
                            ),
                      ),
                    ),
                  )
                : isUnlocked
                    ? NeonButton(
                        label: 'SELECT CAR',
                        icon: Icons.check_circle_outline,
                        color: AppColors.neonCyan,
                        onPressed: () {
                          ref
                              .read(gameSaveProvider.notifier)
                              .selectCar(car.id);
                        },
                      )
                    : NeonButton(
                        label: 'UNLOCK  •  ${car.price} COINS',
                        icon: Icons.lock_open_rounded,
                        color: AppColors.neonPurple,
                        onPressed: () => _unlockCar(car),
                      ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  void _unlockCar(CarModel car) async {
    final spent = await ref.read(gameSaveProvider.notifier).spendCoins(car.price);
    if (spent) {
      await ref.read(gameSaveProvider.notifier).unlockCar(car.id);
      _showSnack('${car.name} unlocked! 🎉');
    } else {
      _showSnack('Not enough coins!', isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.dangerRed : AppColors.neonGreen,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _CarCard extends StatelessWidget {
  final CarModel car;
  final bool isActive;
  final bool isUnlocked;
  final bool isSelected;

  const _CarCard({
    required this.car,
    required this.isActive,
    required this.isUnlocked,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isActive ? 1.0 : 0.85,
      duration: const Duration(milliseconds: 300),
      child: AnimatedOpacity(
        opacity: isActive ? 1.0 : 0.5,
        duration: const Duration(milliseconds: 300),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? AppColors.neonGreen
                  : car.primaryColor.withOpacity(0.5),
              width: isActive ? 1.5 : 0.5,
            ),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: car.primaryColor.withOpacity(0.25),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              Center(
                child: CustomPaint(
                  size: const Size(100, 140),
                  painter: _GarageCarPainter(
                    primaryColor: car.primaryColor,
                    accentColor: car.accentColor,
                  ),
                ),
              ),
              if (!isUnlocked)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(Icons.lock_rounded,
                        color: AppColors.textSecondary, size: 40),
                  ),
                ),
              if (isSelected)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.neonGreen.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.neonGreen.withOpacity(0.5)),
                    ),
                    child: Text(
                      'ACTIVE',
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 8,
                        color: AppColors.neonGreen,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GarageCarPainter extends CustomPainter {
  final Color primaryColor;
  final Color accentColor;

  _GarageCarPainter({required this.primaryColor, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [primaryColor, primaryColor.withOpacity(0.6)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    final glowPaint = Paint()
      ..color = primaryColor.withOpacity(0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);

    final bodyPath = Path()
      ..moveTo(cx - 28, h)
      ..lineTo(cx - 35, h * 0.6)
      ..lineTo(cx - 22, h * 0.28)
      ..lineTo(cx - 12, h * 0.05)
      ..lineTo(cx + 12, h * 0.05)
      ..lineTo(cx + 22, h * 0.28)
      ..lineTo(cx + 35, h * 0.6)
      ..lineTo(cx + 28, h)
      ..close();

    canvas.drawPath(bodyPath, glowPaint);
    canvas.drawPath(bodyPath, bodyPaint);

    // Window
    final windowPaint = Paint()..color = accentColor.withOpacity(0.7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, h * 0.22), width: 36, height: 26),
        const Radius.circular(6),
      ),
      windowPaint,
    );

    // Headlights
    final lightPaint = Paint()
      ..color = Colors.yellow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(Offset(cx - 16, h * 0.07), 5, lightPaint);
    canvas.drawCircle(Offset(cx + 16, h * 0.07), 5, lightPaint);

    // Tail lights
    final tailPaint = Paint()
      ..color = accentColor.withOpacity(0.8)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawRect(Rect.fromLTWH(cx - 30, h * 0.93, 18, 5), tailPaint);
    canvas.drawRect(Rect.fromLTWH(cx + 12, h * 0.93, 18, 5), tailPaint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _StatBar extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _StatBar(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 11,
                    letterSpacing: 1,
                  )),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.bgCardGlow,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              FractionallySizedBox(
                widthFactor: value,
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.6), color],
                    ),
                    borderRadius: BorderRadius.circular(3),
                    boxShadow: [
                      BoxShadow(color: color.withOpacity(0.4), blurRadius: 6),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text('${(value * 10).toStringAsFixed(1)}',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: color)),
      ],
    );
  }
}
