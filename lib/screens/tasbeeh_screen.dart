import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tasbeeh_provider.dart';
import '../widgets/tasbeeh_counter.dart';
import '../widgets/azkar_list_drawer.dart';
import '../widgets/ramadan_lights.dart';
import '../widgets/ramadan_decorations.dart';

/// Main Tasbeeh Screen
/// الشاشة الرئيسية للسبحة
class TasbeehScreen extends StatelessWidget {
  const TasbeehScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ✅ جلب حجم الشاشة هنا
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E2E),
      appBar: AppBar(
        title: const Text(
          'السبحة الإلكترونية',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF2A2A3E),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _showSettingsBottomSheet(context),
          ),
          Consumer<TasbeehProvider>(
            builder: (context, provider, child) {
              return Padding(
                padding: const EdgeInsets.all(12.0),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${provider.totalCount}',
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      drawer: const AzkarListDrawer(),
      body: Stack(
        children: [
          // Floating stars background
          const Positioned.fill(
            child: FloatingStars(),
          ),

          // Main content
          Consumer<TasbeehProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return const Center(
                  child: CircularProgressIndicator(color: Colors.amber),
                );
              }

              if (provider.currentAzkar == null) {
                return const Center(
                  child: Text(
                    'لا توجد أذكار متاحة',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                );
              }

              return Column(
                children: [
                  // ✅ حبل النور - نسبة من الشاشة
                  SizedBox(
                    height: screenHeight * 0.13,
                    child: const RamadanLightsDecoration(),
                  ),

                  // ✅ قسم الذكر - نسبة من الشاشة
                  SizedBox(
                    height: screenHeight * 0.28,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            const Color(0xFF2A2A3E),
                            const Color(0xFF1E1E2E),
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const RamadanGreetingBadge(),
                          const SizedBox(height: 10),

                          // Category badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                              border:
                                  Border.all(color: Colors.amber, width: 1),
                            ),
                            child: Text(
                              provider.currentAzkar!.category,
                              style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),

                          // Azkar text
                          Expanded(
                            child: Center(
                              child: SingleChildScrollView(
                                child: Text(
                                  provider.currentAzkar!.zikr,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white,
                                    // ✅ font size responsive
                                    fontSize: screenHeight * 0.030,
                                    fontFamily: 'Cairo',
                                    fontWeight: FontWeight.bold,
                                    height: 1.8,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Description
                          if (provider.currentAzkar!.description.isNotEmpty)
                            Text(
                              provider.currentAzkar!.description,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.7),
                                fontSize: 13,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                        ],
                      ),
                    ),
                  ),

                  // ✅ العداد - باقي المساحة
                  Expanded(
                    child: TasbeehCounter(),
                  ),

                  // Navigation buttons
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: screenHeight * 0.015,
                    ),
                    child: Row(
                      children: [
                        // Previous button
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: provider.previousAzkar,
                            icon: const Icon(Icons.arrow_back_ios, size: 16),
                            label: const Text('السابق'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2A2A3E),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                  vertical: screenHeight * 0.018),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 16),

                        // Reset button
                        ElevatedButton(
                          onPressed: () =>
                              _showResetDialog(context, provider),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade400,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.all(14),
                            shape: const CircleBorder(),
                          ),
                          child: const Icon(Icons.refresh, size: 26),
                        ),

                        const SizedBox(width: 16),

                        // Next button
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: provider.nextAzkar,
                            icon: const Icon(Icons.arrow_forward_ios, size: 16),
                            label: const Text('التالي'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2A2A3E),
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                  vertical: screenHeight * 0.018),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context, TasbeehProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3E),
        title: const Text(
          'إعادة تعيين',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'هل تريد إعادة تعيين العداد الحالي؟',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.reset();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.black,
            ),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  void _showSettingsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2A2A3E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Consumer<TasbeehProvider>(
        builder: (context, provider, child) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'الإعدادات',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                SwitchListTile(
                  title: const Text(
                    'الصوت',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: const Text(
                    'تشغيل الصوت عند العد',
                    style: TextStyle(color: Colors.white70),
                  ),
                  value: provider.isSoundEnabled,
                  onChanged: (value) => provider.toggleSound(),
                  activeColor: Colors.amber,
                ),

                SwitchListTile(
                  title: const Text(
                    'الاهتزاز',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: const Text(
                    'تشغيل الاهتزاز عند العد',
                    style: TextStyle(color: Colors.white70),
                  ),
                  value: provider.isVibrationEnabled,
                  onChanged: (value) => provider.toggleVibration(),
                  activeColor: Colors.amber,
                ),

                const SizedBox(height: 10),

                ElevatedButton.icon(
                  onPressed: () {
                    provider.resetAll();
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('إعادة تعيين الكل'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
