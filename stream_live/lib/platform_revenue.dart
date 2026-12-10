import 'package:shared_preferences/shared_preferences.dart';

class PlatformRevenue {
  static int totalCommissionNeon = 140; // Стартовый фонд комиссии (20%)
  static final List<Map<String, String>> ledger = [
    {'source': 'Комиссия с покупки в Гареме (20%)', 'amount': '+100 ⚡ NEON', 'kzt': '+500 ₸', 'time': 'Сегодня'},
    {'source': 'Комиссия с подарка в эфире (20%)', 'amount': '+40 ⚡ NEON', 'kzt': '+200 ₸', 'time': 'Вчера'},
  ];

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    totalCommissionNeon = prefs.getInt('sl_platform_commission') ?? 140;
  }

  /// Регистрирует сделку: 80% уходит автору/продавцу, 20% — на счёт платформы
  static Future<int> recordTransaction({
    required String title,
    required int totalNeon,
  }) async {
    final fee = (totalNeon * 0.20).round();
    final authorShare = totalNeon - fee;
    totalCommissionNeon += fee;
    ledger.insert(0, {
      'source': '$title (20% от $totalNeon NEON)',
      'amount': '+$fee ⚡ NEON',
      'kzt': '+${fee * 5} ₸',
      'time': 'Только что',
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('sl_platform_commission', totalCommissionNeon);
    return authorShare;
  }

  static Future<void> resetAfterPayout() async {
    totalCommissionNeon = 0;
    ledger.insert(0, {
      'source': 'Вывод дохода платформы на счёт владельца',
      'amount': '0 ⚡ NEON',
      'kzt': 'Выплачено',
      'time': 'Только что',
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('sl_platform_commission', 0);
  }
}
