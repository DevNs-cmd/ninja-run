import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame/game.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';
import 'package:cyber_drift_racer/game/world/cyber_drift_game.dart';
import 'package:cyber_drift_racer/presentation/providers/game_providers.dart';
import 'package:cyber_drift_racer/presentation/widgets/hud/game_hud.dart';
import 'package:cyber_drift_racer/presentation/screens/home/main_menu_screen.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  late CyberDriftGame _game;
  bool _isPaused = false;
  bool _isGameOver = false;
  int _score = 0;
  int _coins = 0;
  double _nitroCharge = 0.0;

  @override
  void initState() {
    super.initState();
    _game = CyberDriftGame(
      onScoreUpdate: (score, coins) {
        if (mounted) setState(() {
          _score = score;
          _coins = coins;
        });
      },
      onGameOver: () {
        if (mounted) setState(() => _isGameOver = true);
        _handleGameOver();
      },
      onNitroUpdate: (charge) {
        if (mounted) setState(() => _nitroCharge = charge);
      },
    );

    ref.read(gameStateProvider.notifier).startGame();
  }

  void _handleGameOver() async {
    final notifier = ref.read(gameSaveProvider.notifier);
    await notifier.updateHighScore(_score);
    await notifier.addCoins(_coins);
    await notifier.incrementGamesPlayed();
  }

  void _togglePause() {
    setState(() => _isPaused = !_isPaused);
    if (_isPaused) {
      _game.pauseGame();
    } else {
      _game.resumeGame();
    }
  }

  void _activateNitro() => _game.activateNitro();
  void _deactivateNitro() => _game.deactivateNitro();

  void _restartGame() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const GameScreen(),
        transitionDuration: Duration.zero,
      ),
    );
  }

  void _returnToMenu() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainMenuScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Stack(
        children: [
          // Flame game view
          GameWidget(game: _game),

          // HUD overlay
          if (!_isGameOver)
            GameHud(
              score: _score,
              coins: _coins,
              nitroCharge: _nitroCharge,
              isPaused: _isPaused,
              onPause: _togglePause,
              onNitroStart: _activateNitro,
              onNitroEnd: _deactivateNitro,
            ),

          // Pause menu
          if (_isPaused && !_isGameOver) _PauseOverlay(
            onResume: _togglePause,
            onRestart: _restartGame,
            onMenu: _returnToMenu,
            score: _score,
          ),

          // Game over screen
          if (_isGameOver) _GameOverOverlay(
            score: _score,
            coins: _coins,
            highScore: ref.watch(gameSaveProvider).highScore,
            onRestart: _restartGame,
            onMenu: _returnToMenu,
          ),
        ],
      ),
    );
  }
}

// ─── Pause Overlay ───────────────────────────────────────────────────────────

class _PauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onMenu;
  final int score;

  const _PauseOverlay({
    required this.onResume,
    required this.onRestart,
    required this.onMenu,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.75),
      child: Center(
        child: Container(
          width: 280,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.neonCyan.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: AppColors.neonCyan.withOpacity(0.2),
                blurRadius: 30,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('PAUSED',
                  style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 8),
              Text('SCORE: $score',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.neonYellow,
                      )),
              const SizedBox(height: 28),
              _OverlayButton(
                label: 'RESUME',
                color: AppColors.neonCyan,
                onTap: onResume,
              ),
              const SizedBox(height: 12),
              _OverlayButton(
                label: 'RESTART',
                color: AppColors.neonPurple,
                onTap: onRestart,
              ),
              const SizedBox(height: 12),
              _OverlayButton(
                label: 'MAIN MENU',
                color: AppColors.textSecondary,
                outlined: true,
                onTap: onMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Game Over Overlay ───────────────────────────────────────────────────────

class _GameOverOverlay extends StatelessWidget {
  final int score;
  final int coins;
  final int highScore;
  final VoidCallback onRestart;
  final VoidCallback onMenu;

  const _GameOverOverlay({
    required this.score,
    required this.coins,
    required this.highScore,
    required this.onRestart,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    final isNewRecord = score >= highScore;

    return Container(
      color: Colors.black.withOpacity(0.85),
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.neonPink.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: AppColors.neonPink.withOpacity(0.2),
                blurRadius: 30,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'GAME OVER',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: AppColors.neonPink,
                    ),
              ),
              if (isNewRecord) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.neonYellow.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppColors.neonYellow.withOpacity(0.5)),
                  ),
                  child: Text(
                    '🏆 NEW RECORD!',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.neonYellow,
                        ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              _ScoreRow(label: 'SCORE', value: '$score',
                  color: AppColors.neonCyan),
              const SizedBox(height: 8),
              _ScoreRow(label: 'COINS EARNED', value: '+$coins',
                  color: AppColors.coinGold),
              const SizedBox(height: 8),
              _ScoreRow(label: 'BEST', value: '$highScore',
                  color: AppColors.neonYellow),
              const SizedBox(height: 28),
              _OverlayButton(
                label: 'PLAY AGAIN',
                color: AppColors.neonCyan,
                onTap: onRestart,
              ),
              const SizedBox(height: 12),
              _OverlayButton(
                label: 'MAIN MENU',
                color: AppColors.textSecondary,
                outlined: true,
                onTap: onMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ScoreRow({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
        Text(value,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: color)),
      ],
    );
  }
}

class _OverlayButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool outlined;

  const _OverlayButton({
    required this.label,
    required this.color,
    required this.onTap,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 48,
        decoration: BoxDecoration(
          color: outlined ? Colors.transparent : color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.6)),
        ),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: color, letterSpacing: 2),
          ),
        ),
      ),
    );
  }
}
