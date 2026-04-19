/// Azkar Model - نموذج الأذكار
class Azkar {
  final int id;
  final String category;
  final String count;
  final String description;
  final String reference;
  final String zikr;

  Azkar({
    required this.id,
    required this.category,
    required this.count,
    required this.description,
    required this.reference,
    required this.zikr,
  });

  /// Create from JSON
  factory Azkar.fromJson(Map<String, dynamic> json) {
    return Azkar(
      id: json['id'] ?? 0,
      category: json['category'] ?? '',
      count: json['count'] ?? '1',
      description: json['description'] ?? '',
      reference: json['reference'] ?? '',
      zikr: json['zikr'] ?? '',
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'category': category,
      'count': count,
      'description': description,
      'reference': reference,
      'zikr': zikr,
    };
  }

  /// Get count as integer
  int get countAsInt {
    try {
      return int.parse(count);
    } catch (e) {
      return 1;
    }
  }

  @override
  String toString() {
    return 'Azkar(id: $id, zikr: $zikr, count: $count)';
  }
}

/// Category for filtering
enum AzkarCategory {
  morning('أذكار الصباح'),
  evening('أذكار المساء'),
  afterPrayer('أذكار بعد الصلاة'),
  sleeping('أذكار النوم'),
  general('أذكار عامة');

  final String arabicName;
  const AzkarCategory(this.arabicName);
}
