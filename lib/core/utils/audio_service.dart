import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../constants/app_constants.dart';

/// Global audio service singleton
class AudioService {
  AudioService._();
  static final AudioService instance = AudioService._();

  final AudioPlayer _musicPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();

  bool _musicEnabled = true;
  bool _sfxEnabled = true;
  double _musicVolume = 0.7;
  double _sfxVolume = 0.8;

  // ─── Config ────────────────────────────────────────────────────────────────

  void configure({
    required bool musicEnabled,
    required bool sfxEnabled,
    required double musicVolume,
    required double sfxVolume,
  }) {
    _musicEnabled = musicEnabled;
    _sfxEnabled = sfxEnabled;
    _musicVolume = musicVolume;
    _sfxVolume = sfxVolume;
    _musicPlayer.setVolume(_musicVolume);
    _sfxPlayer.setVolume(_sfxVolume);
  }

  // ─── Background Music ──────────────────────────────────────────────────────

  Future<void> playMenuMusic() async {
    if (!_musicEnabled) return;
    try {
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.setVolume(_musicVolume);
      // await _musicPlayer.play(AssetSource('${AppConstants.audioPath}menu_music.mp3'));
    } catch (_) {}
  }

  Future<void> playGameMusic() async {
    if (!_musicEnabled) return;
    try {
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.setVolume(_musicVolume);
      // await _musicPlayer.play(AssetSource('${AppConstants.audioPath}game_music.mp3'));
    } catch (_) {}
  }

  Future<void> stopMusic() async {
    await _musicPlayer.stop();
  }

  Future<void> pauseMusic() async {
    await _musicPlayer.pause();
  }

  Future<void> resumeMusic() async {
    await _musicPlayer.resume();
  }

  // ─── SFX ──────────────────────────────────────────────────────────────────

  Future<void> playCoinCollect() async {
    if (!_sfxEnabled) return;
    try {
      // await _sfxPlayer.play(AssetSource('${AppConstants.audioPath}coin.wav'));
    } catch (_) {}
  }

  Future<void> playNitroActivate() async {
    if (!_sfxEnabled) return;
    try {
      // await _sfxPlayer.play(AssetSource('${AppConstants.audioPath}nitro.wav'));
    } catch (_) {}
  }

  Future<void> playCrash() async {
    if (!_sfxEnabled) return;
    try {
      // await _sfxPlayer.play(AssetSource('${AppConstants.audioPath}crash.wav'));
    } catch (_) {}
  }

  Future<void> playButtonClick() async {
    if (!_sfxEnabled) return;
    try {
      // await _sfxPlayer.play(AssetSource('${AppConstants.audioPath}click.wav'));
    } catch (_) {}
  }

  Future<void> playReward() async {
    if (!_sfxEnabled) return;
    try {
      // await _sfxPlayer.play(AssetSource('${AppConstants.audioPath}reward.wav'));
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _musicPlayer.dispose();
    await _sfxPlayer.dispose();
  }
}
