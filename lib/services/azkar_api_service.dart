import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/azkar.dart';

/// Azkar API Service
/// خدمة جلب الأذكار من API
class AzkarApiService {
  // استخدام API مجاني للأذكار
  static const String baseUrl = 'https://raw.githubusercontent.com/osamaqarem/azkar-db/master';
  
  /// Get all Azkar
  Future<List<Azkar>> getAllAzkar() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/azkar.json'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(utf8.decode(response.bodyBytes));
        
        List<Azkar> azkarList = [];
        
        // Parse the JSON structure
        if (jsonData is List) {
          azkarList = jsonData.map((item) => Azkar.fromJson(item)).toList();
        } else if (jsonData is Map) {
          // If it's a map with categories
          jsonData.forEach((category, items) {
            if (items is List) {
              for (var item in items) {
                azkarList.add(Azkar.fromJson({
                  ...item,
                  'category': category,
                }));
              }
            }
          });
        }

        return azkarList;
      } else {
        throw Exception('فشل تحميل الأذكار: ${response.statusCode}');
      }
    } catch (e) {
      print('خطأ في تحميل الأذكار: $e');
      // Return default azkar if API fails
      return getDefaultAzkar();
    }
  }

  /// Get Azkar by category
  Future<List<Azkar>> getAzkarByCategory(String category) async {
    final allAzkar = await getAllAzkar();
    return allAzkar.where((azkar) => azkar.category == category).toList();
  }

  /// Default Azkar (offline fallback)
  List<Azkar> getDefaultAzkar() {
    return [
      Azkar(
        id: 1,
        category: 'تسبيح',
        count: '33',
        description: 'سبحان الله',
        reference: 'حديث صحيح',
        zikr: 'سُبْحَانَ اللَّهِ',
      ),
      Azkar(
        id: 2,
        category: 'تحميد',
        count: '33',
        description: 'الحمد لله',
        reference: 'حديث صحيح',
        zikr: 'الْحَمْدُ لِلَّهِ',
      ),
      Azkar(
        id: 3,
        category: 'تكبير',
        count: '34',
        description: 'الله أكبر',
        reference: 'حديث صحيح',
        zikr: 'اللَّهُ أَكْبَرُ',
      ),
      Azkar(
        id: 4,
        category: 'توحيد',
        count: '100',
        description: 'لا إله إلا الله',
        reference: 'حديث صحيح',
        zikr: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      ),
      Azkar(
        id: 5,
        category: 'استغفار',
        count: '100',
        description: 'أستغفر الله',
        reference: 'حديث صحيح',
        zikr: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ',
      ),
      Azkar(
        id: 6,
        category: 'صلاة على النبي',
        count: '100',
        description: 'الصلاة على النبي',
        reference: 'حديث صحيح',
        zikr: 'اللَّهُمَّ صَلِّ وَسَلِّمْ عَلَى نَبِيِّنَا مُحَمَّدٍ',
      ),
      Azkar(
        id: 7,
        category: 'تسبيح',
        count: '100',
        description: 'سبحان الله وبحمده',
        reference: 'متفق عليه',
        zikr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      ),
      Azkar(
        id: 8,
        category: 'تسبيح',
        count: '100',
        description: 'سبحان الله العظيم',
        reference: 'صحيح البخاري',
        zikr: 'سُبْحَانَ اللَّهِ الْعَظِيمِ وَبِحَمْدِهِ',
      ),
    ];
  }

  /// Cache helper - للحفظ المحلي
  static const String cacheKey = 'azkar_cache';
  
  /// Save to cache (يمكن استخدام shared_preferences)
  Future<void> saveToCache(List<Azkar> azkarList) async {
    // Implementation with shared_preferences
    // final prefs = await SharedPreferences.getInstance();
    // final jsonString = json.encode(azkarList.map((a) => a.toJson()).toList());
    // await prefs.setString(cacheKey, jsonString);
  }

  /// Load from cache
  Future<List<Azkar>?> loadFromCache() async {
    // Implementation with shared_preferences
    // final prefs = await SharedPreferences.getInstance();
    // final jsonString = prefs.getString(cacheKey);
    // if (jsonString != null) {
    //   final List jsonData = json.decode(jsonString);
    //   return jsonData.map((item) => Azkar.fromJson(item)).toList();
    // }
    return null;
  }
}
