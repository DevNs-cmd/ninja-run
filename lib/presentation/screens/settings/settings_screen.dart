import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cyber_drift_racer/core/theme/app_theme.dart';
import 'package:cyber_drift_racer/presentation/providers/game_providers.dart';
import 'package:cyber_drift_racer/presentation/widgets/common/cyber_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        title: Text('SETTINGS',
            style: Theme.of(context).textTheme.headlineLarge),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: AppColors.neonCyan),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        children: [
          // ─── Audio Section ──────────────────────────────────────────────
          _SectionHeader('AUDIO'),
          CyberCard(
            child: Column(
              children: [
                _ToggleTile(
                  label: 'Background Music',
                  icon: Icons.music_note_rounded,
                  value: settings.musicEnabled,
                  onChanged: (_) => notifier.toggleMusic(),
                  color: AppColors.neonPurple,
                ),
                if (settings.musicEnabled) ...[
                  const CyberDivider(),
                  _SliderTile(
                    label: 'Music Volume',
                    value: settings.musicVolume,
                    color: AppColors.neonPurple,
                    onChanged: notifier.setMusicVolume,
                  ),
                ],
                const CyberDivider(),
                _ToggleTile(
                  label: 'Sound Effects',
                  icon: Icons.volume_up_rounded,
                  value: settings.sfxEnabled,
                  onChanged: (_) => notifier.toggleSfx(),
                  color: AppColors.neonCyan,
                ),
                if (settings.sfxEnabled) ...[
                  const CyberDivider(),
                  _SliderTile(
                    label: 'SFX Volume',
                    value: settings.sfxVolume,
                    color: AppColors.neonCyan,
                    onChanged: notifier.setSfxVolume,
                  ),
                ],
              ],
            ),
          ).animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 20),

          // ─── Controls Section ───────────────────────────────────────────
          _SectionHeader('CONTROLS & FEEDBACK'),
          CyberCard(
            child: Column(
              children: [
                _ToggleTile(
                  label: 'Vibration',
                  icon: Icons.vibration_rounded,
                  value: settings.vibrationEnabled,
                  onChanged: (_) async {
                    // Toggle vibration (extend notifier for this)
                  },
                  color: AppColors.neonGreen,
                ),
                const CyberDivider(),
                _ToggleTile(
                  label: 'Notifications',
                  icon: Icons.notifications_rounded,
                  value: settings.notificationsEnabled,
                  onChanged: (_) async {},
                  color: AppColors.neonOrange,
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 20),

          // ─── Profile Section ────────────────────────────────────────────
          _SectionHeader('PROFILE'),
          CyberCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('PILOT NAME',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 10,
                          letterSpacing: 2,
                        )),
                const SizedBox(height: 8),
                _PlayerNameField(
                  initialName: settings.playerName,
                  onSave: notifier.setPlayerName,
                ),
              ],
            ),
          ).animate().fadeIn(delay: 300.ms),
          const SizedBox(height: 20),

          // ─── About Section ──────────────────────────────────────────────
          _SectionHeader('ABOUT'),
          CyberCard(
            child: Column(
              children: [
                _InfoTile(label: 'Game Version', value: '1.0.0'),
                const CyberDivider(),
                _InfoTile(label: 'Engine', value: 'Flutter + Flame'),
                const CyberDivider(),
                _InfoTile(label: 'Developer', value: 'Cyber Drift Studio'),
              ],
            ),
          ).animate().fadeIn(delay: 400.ms),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 4, left: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.neonCyan,
              letterSpacing: 3,
              fontSize: 11,
            ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color color;

  const _ToggleTile({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: value ? color.withOpacity(0.15) : AppColors.bgCardGlow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: value ? color.withOpacity(0.5) : AppColors.textMuted,
            ),
          ),
          child: Icon(icon,
              color: value ? color : AppColors.textMuted, size: 18),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: value
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  )),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: color,
          activeTrackColor: color.withOpacity(0.3),
          inactiveThumbColor: AppColors.textMuted,
          inactiveTrackColor: AppColors.bgCardGlow,
        ),
      ],
    );
  }
}

class _SliderTile extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final ValueChanged<double> onChanged;

  const _SliderTile({
    required this.label,
    required this.value,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label,
                style: Theme.of(context).textTheme.bodyMedium),
            const Spacer(),
            Text(
              '${(value * 100).toInt()}%',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: color),
            ),
          ],
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: color,
            inactiveTrackColor: AppColors.bgCardGlow,
            thumbColor: color,
            overlayColor: color.withOpacity(0.2),
            trackHeight: 3,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
          ),
          child: Slider(
            value: value,
            onChanged: onChanged,
            min: 0,
            max: 1,
          ),
        ),
      ],
    );
  }
}

class _PlayerNameField extends StatefulWidget {
  final String initialName;
  final ValueChanged<String> onSave;

  const _PlayerNameField({required this.initialName, required this.onSave});

  @override
  State<_PlayerNameField> createState() => _PlayerNameFieldState();
}

class _PlayerNameFieldState extends State<_PlayerNameField> {
  late TextEditingController _ctrl;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _editing
              ? TextField(
                  controller: _ctrl,
                  autofocus: true,
                  maxLength: 12,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.neonCyan,
                      ),
                  decoration: InputDecoration(
                    counterText: '',
                    border: OutlineInputBorder(
                      borderSide: BorderSide(
                          color: AppColors.neonCyan.withOpacity(0.5)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                          color: AppColors.neonCyan.withOpacity(0.3)),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide:
                          const BorderSide(color: AppColors.neonCyan, width: 1.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: AppColors.bgCardGlow,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                  ),
                )
              : Text(
                  widget.initialName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.neonCyan,
                      ),
                ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () {
            if (_editing) {
              if (_ctrl.text.trim().isNotEmpty) {
                widget.onSave(_ctrl.text.trim());
              }
            }
            setState(() => _editing = !_editing);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.neonCyan.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.neonCyan.withOpacity(0.4)),
            ),
            child: Text(
              _editing ? 'SAVE' : 'EDIT',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label,
              style: Theme.of(context).textTheme.bodyMedium),
        ),
        Text(value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.neonCyan,
                )),
      ],
    );
  }
}
