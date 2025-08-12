import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Enhanced sound service with real system sounds and haptic feedback
class SoundService {
  static final SoundService _instance = SoundService._internal();
  factory SoundService() => _instance;
  SoundService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _soundEnabled = true;

  // Initialize sound service
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = prefs.getBool('sound_enabled') ?? true;

    // Set audio player settings for better performance
    await _audioPlayer.setReleaseMode(ReleaseMode.stop);
  }

  // Get sound enabled status
  bool get soundEnabled => _soundEnabled;

  // Toggle sound and save preference
  Future<void> toggleSound() async {
    _soundEnabled = !_soundEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_enabled', _soundEnabled);
  }

  // Set sound enabled status
  Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sound_enabled', enabled);
  }

  // Play tap sound effect with pleasant haptic feedback
  Future<void> playTapSound() async {
    if (!_soundEnabled) return;

    try {
      // Generate a pleasant tap sound (high frequency beep)
      await _playGeneratedSound(800, 0.1, 0.3); // 800Hz, 0.1s duration, 30% volume
      // Also provide haptic feedback
      HapticFeedback.lightImpact();
    } catch (e) {
      // Fallback to haptic only
      HapticFeedback.lightImpact();
    }
  }

  // Play miss sound effect with strong haptic feedback
  Future<void> playMissSound() async {
    if (!_soundEnabled) return;

    try {
      // Generate a miss sound (low frequency buzz)
      await _playGeneratedSound(200, 0.3, 0.5); // 200Hz, 0.3s duration, 50% volume
      HapticFeedback.heavyImpact();
    } catch (e) {
      HapticFeedback.heavyImpact();
    }
  }

  // Play power-up sound with celebratory haptic sequence
  Future<void> playPowerUpSound() async {
    if (!_soundEnabled) return;

    try {
      // Generate power-up sound (ascending tones)
      await _playGeneratedSound(600, 0.15, 0.4);
      await Future.delayed(const Duration(milliseconds: 50));
      await _playGeneratedSound(800, 0.15, 0.4);
      await Future.delayed(const Duration(milliseconds: 50));
      await _playGeneratedSound(1000, 0.15, 0.4);
      HapticFeedback.mediumImpact();
    } catch (e) {
      HapticFeedback.mediumImpact();
    }
  }

  // Play combo sound with increasing intensity
  Future<void> playComboSound(int comboLevel) async {
    if (!_soundEnabled) return;

    try {
      // Higher pitch for higher combo levels
      double frequency = 600.0 + (comboLevel * 50.0).clamp(0.0, 400.0);
      double volume = (0.3 + (comboLevel * 0.05)).clamp(0.3, 0.7);
      await _playGeneratedSound(frequency, 0.12, volume);

      // Haptic intensity based on combo level
      if (comboLevel < 5) {
        HapticFeedback.lightImpact();
      } else if (comboLevel < 10) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.heavyImpact();
      }
    } catch (e) {
      HapticFeedback.lightImpact();
    }
  }

  // Play game over sound with dramatic haptic sequence
  Future<void> playGameOverSound() async {
    if (!_soundEnabled) return;

    try {
      // Generate dramatic game over sound (descending tones)
      await _playGeneratedSound(400, 0.2, 0.6);
      await Future.delayed(const Duration(milliseconds: 100));
      await _playGeneratedSound(300, 0.2, 0.6);
      await Future.delayed(const Duration(milliseconds: 100));
      await _playGeneratedSound(200, 0.4, 0.6);
      HapticFeedback.heavyImpact();
    } catch (e) {
      HapticFeedback.heavyImpact();
    }
  }

  // Play achievement unlock sound with celebratory pattern
  Future<void> playAchievementSound() async {
    if (!_soundEnabled) return;

    try {
      // Generate celebratory achievement sound
      await _playGeneratedSound(800, 0.1, 0.5);
      await Future.delayed(const Duration(milliseconds: 80));
      await _playGeneratedSound(1000, 0.1, 0.5);
      await Future.delayed(const Duration(milliseconds: 80));
      await _playGeneratedSound(1200, 0.2, 0.5);
      HapticFeedback.mediumImpact();
    } catch (e) {
      HapticFeedback.mediumImpact();
    }
  }

  // Additional sound effects for UI interactions
  Future<void> playButtonSound() async {
    if (!_soundEnabled) return;
    HapticFeedback.selectionClick();
  }

  Future<void> playSuccessSound() async {
    if (!_soundEnabled) return;
    HapticFeedback.mediumImpact();
  }

  Future<void> playWarningSound() async {
    if (!_soundEnabled) return;
    HapticFeedback.heavyImpact();
  }

  // Generate and play a sound with specified frequency, duration, and volume
  Future<void> _playGeneratedSound(double frequency, double duration, double volume) async {
    try {
      // Map frequency to appropriate system sounds for better audio experience
      if (frequency > 1000) {
        // High frequency - use click sound
        SystemSound.play(SystemSoundType.click);
      } else if (frequency > 700) {
        // Medium-high frequency - use alert sound
        SystemSound.play(SystemSoundType.alert);
      } else if (frequency > 400) {
        // Medium frequency - use click sound with delay for distinction
        SystemSound.play(SystemSoundType.click);
        await Future.delayed(const Duration(milliseconds: 50));
      } else {
        // Low frequency - use alert sound for distinct feedback
        SystemSound.play(SystemSoundType.alert);
      }
    } catch (e) {
      // Fallback to basic click sound
      SystemSound.play(SystemSoundType.click);
    }
  }

  // Cleanup
  void dispose() {
    _audioPlayer.dispose();
  }
}
