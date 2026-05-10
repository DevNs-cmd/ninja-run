import 'package:flutter/material.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';

class GameHud extends StatelessWidget {
  final int score;
  final int coins;
  final double nitroCharge;
  final bool isPaused;
  final VoidCallback onPause;
  final VoidCallback onNitroStart;
  final VoidCallback onNitroEnd;

  const GameHud({
    super.key,
    required this.score,
    required this.coins,
    required this.nitroCharge,
    required this.isPaused,
    required this.onPause,
    required this.onNitroStart,
    required this.onNitroEnd,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          // Top HUD
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _TopHud(
              score: score,
              coins: coins,
              onPause: onPause,
            ),
          ),
          // Nitro button (bottom right)
          Positioned(
            bottom: 32,
            right: 24,
            child: _NitroButton(
              charge: nitroCharge,
              onStart: onNitroStart,
              onEnd: onNitroEnd,
            ),
          ),
          // Speed indicator (bottom left)
          Positioned(
            bottom: 32,
            left: 24,
            child: _NitroBar(charge: nitroCharge),
          ),
        ],
      ),
    );
  }
}

class _TopHud extends StatelessWidget {
  final int score;
  final int coins;
  final VoidCallback onPause;

  const _TopHud({required this.score, required this.coins, required this.onPause});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.7),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        children: [
          // Score
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('SCORE',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 10,
                          letterSpacing: 2,
                        )),
                Text(
                  '$score',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: AppColors.neonCyan,
                        fontSize: 28,
                      ),
                ),
              ],
            ),
          ),
          // Pause button
          GestureDetector(
            onTap: onPause,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.bgCard.withOpacity(0.8),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.neonCyan.withOpacity(0.4)),
              ),
              child: const Icon(Icons.pause_rounded,
                  color: AppColors.neonCyan, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          // Coins
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('COINS',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 10,
                          letterSpacing: 2,
                        )),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.monetization_on_rounded,
                        color: AppColors.coinGold, size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '$coins',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppColors.coinGold,
                                fontSize: 24,
                              ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NitroButton extends StatefulWidget {
  final double charge;
  final VoidCallback onStart;
  final VoidCallback onEnd;

  const _NitroButton({
    required this.charge,
    required this.onStart,
    required this.onEnd,
  });

  @override
  State<_NitroButton> createState() => _NitroButtonState();
}

class _NitroButtonState extends State<_NitroButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  bool get _isAvailable => widget.charge > 0.2;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => widget.onStart(),
      onTapUp: (_) => widget.onEnd(),
      onTapCancel: () => widget.onEnd(),
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (_, child) => Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.bgCard,
            border: Border.all(
              color: _isAvailable
                  ? AppColors.neonCyan
                      .withOpacity(0.6 + 0.4 * _pulse.value)
                  : AppColors.textMuted,
              width: 2,
            ),
            boxShadow: _isAvailable
                ? [
                    BoxShadow(
                      color: AppColors.neonCyan
                          .withOpacity(0.3 * _pulse.value),
                      blurRadius: 20,
                      spreadRadius: 4,
                    ),
                  ]
                : null,
          ),
          child: child,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.flash_on_rounded,
              color: _isAvailable ? AppColors.neonCyan : AppColors.textMuted,
              size: 28,
            ),
            Text(
              'NITRO',
              style: TextStyle(
                fontFamily: 'Orbitron',
                fontSize: 9,
                letterSpacing: 1,
                color:
                    _isAvailable ? AppColors.neonCyan : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NitroBar extends StatelessWidget {
  final double charge;
  const _NitroBar({required this.charge});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('NITRO',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 9,
                  letterSpacing: 2,
                  color: AppColors.neonCyan,
                )),
        const SizedBox(height: 4),
        Container(
          width: 10,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: AppColors.neonCyan.withOpacity(0.3)),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              height: 80 * charge,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                gradient: const LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [AppColors.neonCyan, AppColors.neonPurple],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.neonCyan.withOpacity(0.5),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
