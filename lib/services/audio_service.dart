import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';

/// Audio & Haptic Service
/// خدمة الصوت والاهتزاز
class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  /// Initialize
  Future<void> initialize() async {
    await _audioPlayer.setReleaseMode(ReleaseMode.stop);
    
    // Check if device supports vibration
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator != true) {
      _vibrationEnabled = false;
    }
  }

  /// Play click sound
  Future<void> playClickSound() async {
    if (!_soundEnabled) return;
    
    try {
      // يمكنك استخدام ملف صوت محلي أو صوت من الـ assets
      await _audioPlayer.play(AssetSource('sounds/click.mp3'));
    } catch (e) {
      print('خطأ في تشغيل الصوت: $e');
    }
  }

  /// Play completion sound (عند الوصول للعدد المطلوب)
  Future<void> playCompletionSound() async {
    if (!_soundEnabled) return;
    
    try {
      await _audioPlayer.play(AssetSource('sounds/complete.mp3'));
    } catch (e) {
      print('خطأ في تشغيل صوت الإنجاز: $e');
    }
  }

  /// Vibrate (light haptic feedback)
  Future<void> vibrate({int duration = 50}) async {
    if (!_vibrationEnabled) return;
    
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        await Vibration.vibrate(duration: duration);
      }
    } catch (e) {
      print('خطأ في الاهتزاز: $e');
    }
  }

  /// Heavy vibration (عند الإنجاز)
  Future<void> vibrateHeavy() async {
    if (!_vibrationEnabled) return;
    
    try {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        // Pattern: wait 0ms, vibrate 100ms, wait 50ms, vibrate 100ms
        await Vibration.vibrate(
          pattern: [0, 100, 50, 100],
        );
      }
    } catch (e) {
      print('خطأ في الاهتزاز القوي: $e');
    }
  }

  /// Toggle sound
  void toggleSound() {
    _soundEnabled = !_soundEnabled;
  }

  /// Toggle vibration
  void toggleVibration() {
    _vibrationEnabled = !_vibrationEnabled;
  }

  /// Getters
  bool get isSoundEnabled => _soundEnabled;
  bool get isVibrationEnabled => _vibrationEnabled;

  /// Dispose
  void dispose() {
    _audioPlayer.dispose();
  }
}
