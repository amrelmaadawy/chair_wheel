import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Helpers {
  // تنسيق التاريخ والوقت
  static String formatDateTime(DateTime dateTime, {bool timeOnly = false}) {
    if (timeOnly) {
      return DateFormat('HH:mm:ss').format(dateTime);
    }
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);
  }
  
  // تنسيق الرقم (تقريبه)
  static String formatNumber(double number, {int decimals = 1}) {
    return number.toStringAsFixed(decimals);
  }
  
  // الحصول على لون الحالة حسب القيمة
  static Color getStatusColor(double value, double min, double max) {
    double percentage = (value - min) / (max - min);
    
    if (percentage < 0.3 || percentage > 0.9) return Colors.red;
    if (percentage < 0.4 || percentage > 0.8) return Colors.orange;
    return Colors.green;
  }
  
  // الحصول على نص الحالة
  static String getStatusText(double value, double min, double max) {
    double percentage = (value - min) / (max - min);
    
    if (percentage < 0.3) return 'LOW';
    if (percentage > 0.9) return 'HIGH';
    if (percentage < 0.4) return 'BELOW NORMAL';
    if (percentage > 0.8) return 'ABOVE NORMAL';
    return 'NORMAL';
  }
  
  // تحويل جهد البطارية إلى نسبة مئوية
  static double voltageToPercentage(double voltage) {
    // 12.6V = 100%, 11.4V = 0% (ل بطارية 12V)
    return ((voltage - 11.4) / (12.6 - 11.4) * 100).clamp(0, 100);
  }
  
  // تحويل النسبة المئوية إلى جهد
  static double percentageToVoltage(double percentage) {
    return 11.4 + (percentage / 100) * (12.6 - 11.4);
  }
  
  // إظهار رسالة تأكيد
  static Future<bool> showConfirmationDialog(
    BuildContext context,
    String title,
    String message,
  ) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ?? false;
  }
  
  // إظهار رسالة نجاح
  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  // إظهار رسالة خطأ
  static void showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }
  
  // تحميل من ملف
  static Future<String> loadAsset(String path) async {
    // ستحتاج لإضافة الملف في pubspec.yaml
    return 'await rootBundle.loadString(path)';
  }
  
  // حفظ في الذاكرة المحلية
  static Future<void> saveToLocalStorage(String key, String value) async {
    // ستستخدم shared_preferences
    // final prefs = await SharedPreferences.getInstance();
    // await prefs.setString(key, value);
  }
  
  // قراءة من الذاكرة المحلية
  static Future<String?> readFromLocalStorage(String key) async {
    // final prefs = await SharedPreferences.getInstance();
    // return prefs.getString(key);
    return null;
  }
  
  // إنشاء ID فريد
  static String generateUniqueId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}