import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';
import 'package:cyber_drift_racer/core/constants/app_constants.dart';
import 'package:cyber_drift_racer/presentation/providers/game_providers.dart';
import 'package:cyber_drift_racer/presentation/widgets/common/neon_button.dart';

class DailyRewardScreen extends ConsumerStatefulWidget {
  const DailyRewardScreen({super.key});

  @override
  ConsumerState<DailyRewardScreen> createState() => _DailyRewardScreenState();
}

class _DailyRewardScreenState extends ConsumerState<DailyRewardScreen>
    with TickerProviderStateMixin {
  late AnimationController _coinController;
  late AnimationController _glowController;
  bool _claimed = false;
  int _rewardAmount = 0;

  // 7-day streak reward amounts
  static const List<int> _streakRewards = [100, 150, 200, 300, 400, 600, 1000];

  @override
  void initState() {
    super.initState();
    _coinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _coinController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _claimReward() async {
    final reward =
        await ref.read(gameSaveProvider.notifier).claimDailyReward();
    if (reward != null) {
      setState(() {
        _claimed = true;
        _rewardAmount = reward;
      });
      _coinController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final save = ref.watch(gameSaveProvider);
    final streak = save.dailyStreakDays;
    final todayStr = _todayString();
    final alreadyClaimed = save.lastDailyRewardDate == todayStr;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.0,
            colors: [Color(0xFF0D1B2E), AppColors.bgDark],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Header
                Text(
                  alreadyClaimed ? 'ALREADY CLAIMED' : 'DAILY REWARD',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        color: AppColors.neonYellow,
                        letterSpacing: 3,
                      ),
                ).animate().fadeIn().slideY(begin: -0.3),
                const SizedBox(height: 8),
                Text(
                  alreadyClaimed
                      ? 'Come back tomorrow for your next reward!'
                      : 'You\'re on a ${streak + 1}-day streak! 🔥',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ).animate(delay: 100.ms).fadeIn(),
                const SizedBox(height: 32),

                // 7-Day streak calendar
                _StreakCalendar(
                  currentStreak: streak,
                  streakRewards: _streakRewards,
                ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.2),

                const SizedBox(height: 40),

                // Coin animation / reward display
                if (_claimed || alreadyClaimed)
                  _ClaimedView(
                    amount: alreadyClaimed ? 0 : _rewardAmount,
                    alreadyClaimed: alreadyClaimed,
                    controller: _coinController,
                    glowController: _glowController,
                  ).animate().scale(begin: const Offset(0.5, 0.5))
                else
                  _RewardPreview(
                    amount: _streakRewards[
                        (streak % _streakRewards.length)],
                    glowController: _glowController,
                  ).animate(delay: 300.ms).fadeIn().scale(),

                const Spacer(),

                // Action buttons
                if (!alreadyClaimed && !_claimed)
                  NeonButton(
                    label: 'CLAIM REWARD',
                    icon: Icons.card_giftcard_rounded,
                    primary: true,
                    color: AppColors.neonYellow,
                    onPressed: _claimReward,
                  ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.3)
                else
                  NeonButton(
                    label: 'CONTINUE',
                    icon: Icons.arrow_forward_rounded,
                    color: AppColors.neonCyan,
                    onPressed: () => Navigator.pop(context),
                  ).animate().fadeIn(),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }
}

class _StreakCalendar extends StatelessWidget {
  final int currentStreak;
  final List<int> streakRewards;

  const _StreakCalendar({
    required this.currentStreak,
    required this.streakRewards,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(7, (i) {
        final isPast = i < currentStreak % 7;
        final isCurrent = i == currentStreak % 7;
        final reward = streakRewards[i];

        return Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 40,
              height: 48,
              decoration: BoxDecoration(
                color: isPast
                    ? AppColors.neonYellow.withOpacity(0.15)
                    : isCurrent
                        ? AppColors.neonYellow.withOpacity(0.25)
                        : AppColors.bgCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isPast
                      ? AppColors.neonYellow.withOpacity(0.5)
                      : isCurrent
                          ? AppColors.neonYellow
                          : AppColors.textMuted.withOpacity(0.3),
                  width: isCurrent ? 2 : 1,
                ),
                boxShadow: isCurrent
                    ? [
                        BoxShadow(
                          color: AppColors.neonYellow.withOpacity(0.3),
                          blurRadius: 12,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: isPast
                    ? const Icon(Icons.check_rounded,
                        color: AppColors.neonYellow, size: 20)
                    : Text(
                        '${i + 1}',
                        style: TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: isCurrent
                              ? AppColors.neonYellow
                              : AppColors.textMuted,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              reward >= 1000 ? '${reward ~/ 1000}K' : '$reward',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 9,
                    color: isCurrent || isPast
                        ? AppColors.coinGold
                        : AppColors.textMuted,
                    letterSpacing: 0,
                  ),
            ),
          ],
        );
      }),
    );
  }
}

class _RewardPreview extends StatelessWidget {
  final int amount;
  final AnimationController glowController;

  const _RewardPreview({required this.amount, required this.glowController});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: glowController,
      builder: (_, child) => Container(
        width: 180,
        height: 180,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.bgCard,
          border: Border.all(
            color: AppColors.neonYellow
                .withOpacity(0.4 + 0.4 * glowController.value),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.neonYellow
                  .withOpacity(0.15 + 0.2 * glowController.value),
              blurRadius: 40,
              spreadRadius: 8,
            ),
          ],
        ),
        child: child,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.monetization_on_rounded,
              color: AppColors.coinGold, size: 52),
          const SizedBox(height: 8),
          Text(
            '+$amount',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: AppColors.neonYellow,
                ),
          ),
          Text('COINS',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(letterSpacing: 3, fontSize: 11)),
        ],
      ),
    );
  }
}

class _ClaimedView extends StatelessWidget {
  final int amount;
  final bool alreadyClaimed;
  final AnimationController controller;
  final AnimationController glowController;

  const _ClaimedView({
    required this.amount,
    required this.alreadyClaimed,
    required this.controller,
    required this.glowController,
  });

  @override
  Widget build(BuildContext context) {
    if (alreadyClaimed) {
      return Column(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.neonGreen.withOpacity(0.1),
              border:
                  Border.all(color: AppColors.neonGreen.withOpacity(0.5), width: 2),
            ),
            child: const Icon(Icons.check_circle_rounded,
                color: AppColors.neonGreen, size: 52),
          ),
          const SizedBox(height: 16),
          Text('See you tomorrow!',
              style: Theme.of(context).textTheme.titleLarge),
        ],
      );
    }

    return AnimatedBuilder(
      animation: controller,
      builder: (_, child) => Transform.scale(
        scale: Curves.elasticOut.transform(controller.value),
        child: child,
      ),
      child: Column(
        children: [
          const Icon(Icons.stars_rounded,
              color: AppColors.neonYellow, size: 80),
          const SizedBox(height: 12),
          Text(
            '+$amount COINS!',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: AppColors.neonYellow,
                ),
          ),
          Text('CLAIMED!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.neonGreen,
                    letterSpacing: 4,
                  )),
        ],
      ),
    );
  }
}
