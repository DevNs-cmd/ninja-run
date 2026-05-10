import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';
import 'package:cyber_drift_racer/presentation/providers/game_providers.dart';
import 'package:cyber_drift_racer/presentation/widgets/common/cyber_card.dart';
import 'package:cyber_drift_racer/data/repositories/leaderboard_repository.dart';

// Provider using the repository
final leaderboardProvider = FutureProvider<List<LeaderboardEntry>>((ref) async {
  final repo = MockLeaderboardRepository(); // Use real one when Firebase is ready
  return repo.getTopScores();
});

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboardAsync = ref.watch(leaderboardProvider);
    final save = ref.watch(gameSaveProvider);
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: Text('LEADERBOARD',
            style: Theme.of(context).textTheme.headlineLarge),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.neonCyan),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Your ranking card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: CyberCard(
              borderColor: AppColors.neonPurple,
              glowing: true,
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.neonPurple.withOpacity(0.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.neonPurple),
                    ),
                    child: const Icon(Icons.person_rounded,
                        color: AppColors.neonPurple, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(settings.playerName,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: AppColors.neonPurple)),
                        Text('YOUR BEST SCORE',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontSize: 10, letterSpacing: 2)),
                      ],
                    ),
                  ),
                  Text(
                    '${save.highScore}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.neonPurple,
                        ),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),
          ),
          // Column headers
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                SizedBox(
                    width: 40,
                    child: Text('RANK',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontSize: 10, letterSpacing: 2))),
                const SizedBox(width: 12),
                Expanded(
                    child: Text('PILOT',
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontSize: 10, letterSpacing: 2))),
                Text('SCORE',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 10, letterSpacing: 2)),
              ],
            ),
          ),
          const _NeonLine(),
          // Leaderboard list
          Expanded(
            child: leaderboardAsync.when(
              loading: () => const Center(child: _NeonLoader()),
              error: (e, _) => Center(
                child: Text('Unable to load rankings\nCheck your connection',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center),
              ),
              data: (entries) => ListView.builder(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                itemCount: entries.length,
                itemBuilder: (_, i) => _LeaderboardTile(
                  entry: entries[i],
                  rank: i + 1,
                  delay: i * 60,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderboardTile extends StatelessWidget {
  final LeaderboardEntry entry;
  final int rank;
  final int delay;

  const _LeaderboardTile({
    required this.entry,
    required this.rank,
    required this.delay,
  });

  Color get _rankColor {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700);
      case 2:
        return const Color(0xFFC0C0C0);
      case 3:
        return const Color(0xFFCD7F32);
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTop3 = rank <= 3;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isTop3
              ? _rankColor.withOpacity(0.07)
              : AppColors.bgCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isTop3
                ? _rankColor.withOpacity(0.4)
                : AppColors.neonCyan.withOpacity(0.1),
          ),
          boxShadow: isTop3
              ? [
                  BoxShadow(
                    color: _rankColor.withOpacity(0.1),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: rank <= 3
                  ? Text(
                      rank == 1
                          ? '🥇'
                          : rank == 2
                              ? '🥈'
                              : '🥉',
                      style: const TextStyle(fontSize: 20),
                    )
                  : Text(
                      '#$rank',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: _rankColor,
                            fontFamily: 'Orbitron',
                          ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                entry.playerName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isTop3 ? _rankColor : AppColors.textPrimary,
                    ),
              ),
            ),
            Text(
              _formatScore(entry.score),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: isTop3 ? _rankColor : AppColors.neonCyan,
                    fontSize: isTop3 ? 20 : 17,
                  ),
            ),
          ],
        ),
      ).animate(delay: Duration(milliseconds: delay)).fadeIn().slideX(begin: 0.2),
    );
  }

  String _formatScore(int score) {
    if (score >= 1000) {
      return '${(score / 1000).toStringAsFixed(1)}K';
    }
    return '$score';
  }
}

class _NeonLine extends StatelessWidget {
  const _NeonLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            AppColors.neonCyan,
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}

class _NeonLoader extends StatefulWidget {
  const _NeonLoader();

  @override
  State<_NeonLoader> createState() => _NeonLoaderState();
}

class _NeonLoaderState extends State<_NeonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Transform.rotate(
            angle: _ctrl.value * 6.28,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppColors.neonCyan.withOpacity(0.2), width: 3),
                gradient: SweepGradient(
                  colors: [
                    AppColors.neonCyan,
                    Colors.transparent,
                  ],
                  startAngle: 0,
                  endAngle: 3.14,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('LOADING RANKINGS...',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(letterSpacing: 2, fontSize: 11)),
      ],
    );
  }
}
