import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/azkar.dart';
import '../services/azkar_api_service.dart';
import '../services/audio_service.dart';

/// Tasbeeh Provider
/// مزود حالة السبحة
class TasbeehProvider with ChangeNotifier {
  // Services
  final AzkarApiService _apiService = AzkarApiService();
  final AudioService _audioService = AudioService();

  // Data
  List<Azkar> _azkarList = [];
  int _currentAzkarIndex = 0;
  int _currentCount = 0;
  int _totalCount = 0;
  bool _isLoading = true;

  // Getters
  List<Azkar> get azkarList => _azkarList;
  Azkar? get currentAzkar => _azkarList.isNotEmpty ? _azkarList[_currentAzkarIndex] : null;
  int get currentAzkarIndex => _currentAzkarIndex;
  int get currentCount => _currentCount;
  int get totalCount => _totalCount;
  bool get isLoading => _isLoading;
  int get targetCount => currentAzkar?.countAsInt ?? 100;
  double get progress => targetCount > 0 ? _currentCount / targetCount : 0;

  /// Initialize
  Future<void> initialize() async {
    await _audioService.initialize();
    await loadAzkar();
    await _loadSavedState();
  }

  /// Load Azkar from API
  Future<void> loadAzkar() async {
    _isLoading = true;
    notifyListeners();

    try {
      _azkarList = await _apiService.getAllAzkar();
      
      if (_azkarList.isEmpty) {
        _azkarList = _apiService.getDefaultAzkar();
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('خطأ في تحميل الأذكار: $e');
      _azkarList = _apiService.getDefaultAzkar();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Increment count (الضغطة الرئيسية)
  Future<void> increment() async {
    // زيادة العداد
    _currentCount++;
    _totalCount++;

    // صوت واهتزاز
    await _audioService.playClickSound();
    await _audioService.vibrate(duration: 30);

    notifyListeners();

    // التحقق من الوصول للهدف
    if (_currentCount >= targetCount) {
      await _onTargetReached();
    }

    // حفظ الحالة
    await _saveState();
  }

  /// On target reached (عند الوصول للعدد المطلوب)
  Future<void> _onTargetReached() async {
    // صوت واهتزاز مميز
    await _audioService.playCompletionSound();
    await _audioService.vibrateHeavy();

    // الانتقال للذكر التالي
    await Future.delayed(const Duration(milliseconds: 500));
    nextAzkar();
  }

  /// Next Azkar
  void nextAzkar() {
    if (_currentAzkarIndex < _azkarList.length - 1) {
      _currentAzkarIndex++;
    } else {
      _currentAzkarIndex = 0; // العودة للبداية
    }
    _currentCount = 0;
    notifyListeners();
    _saveState();
  }

  /// Previous Azkar
  void previousAzkar() {
    if (_currentAzkarIndex > 0) {
      _currentAzkarIndex--;
    } else {
      _currentAzkarIndex = _azkarList.length - 1; // الذهاب للنهاية
    }
    _currentCount = 0;
    notifyListeners();
    _saveState();
  }

  /// Reset current counter
  void reset() {
    _currentCount = 0;
    notifyListeners();
    _saveState();
  }

  /// Reset all
  void resetAll() {
    _currentCount = 0;
    _totalCount = 0;
    _currentAzkarIndex = 0;
    notifyListeners();
    _saveState();
  }

  /// Select specific Azkar
  void selectAzkar(int index) {
    if (index >= 0 && index < _azkarList.length) {
      _currentAzkarIndex = index;
      _currentCount = 0;
      notifyListeners();
      _saveState();
    }
  }

  /// Save state to SharedPreferences
  Future<void> _saveState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('current_azkar_index', _currentAzkarIndex);
      await prefs.setInt('current_count', _currentCount);
      await prefs.setInt('total_count', _totalCount);
    } catch (e) {
      print('خطأ في حفظ الحالة: $e');
    }
  }

  /// Load saved state
  Future<void> _loadSavedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _currentAzkarIndex = prefs.getInt('current_azkar_index') ?? 0;
      _currentCount = prefs.getInt('current_count') ?? 0;
      _totalCount = prefs.getInt('total_count') ?? 0;
      
      // التأكد من أن الفهرس صحيح
      if (_currentAzkarIndex >= _azkarList.length) {
        _currentAzkarIndex = 0;
      }
      
      notifyListeners();
    } catch (e) {
      print('خطأ في تحميل الحالة: $e');
    }
  }

  /// Toggle sound
  void toggleSound() {
    _audioService.toggleSound();
    notifyListeners();
  }

  /// Toggle vibration
  void toggleVibration() {
    _audioService.toggleVibration();
    notifyListeners();
  }

  /// Getters for settings
  bool get isSoundEnabled => _audioService.isSoundEnabled;
  bool get isVibrationEnabled => _audioService.isVibrationEnabled;

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}
