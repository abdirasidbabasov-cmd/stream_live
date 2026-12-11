import 'package:shared_preferences/shared_preferences.dart';

class PlatformRevenue {
  static int totalCommissionNeon = 140;
  static final List<Map<String, String>> ledger = [
    {'source': 'Комиссия с покупки в Гареме (30%)', 'amount': '+100 ⚡ NEON', 'kzt': '+500 ₸', 'time': 'Сегодня'},
    {'source': 'Комиссия с подарка в эфире (30%)', 'amount': '+40 ⚡ NEON', 'kzt': '+200 ₸', 'time': 'Вчера'},
  ];

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    totalCommissionNeon = prefs.getInt('sl_platform_commission') ?? 140;
  }

  static Future<int> recordTransaction({
    required String title,
    required int totalNeon,
  }) async {
    final fee = (totalNeon * 0.30).round();
    final authorShare = totalNeon - fee;
    totalCommissionNeon += fee;
    ledger.insert(0, {
      'source': '$title (30% от $totalNeon NEON)',
      'amount': '+$fee ⚡ NEON',
      'kzt': '+${fee * 5} ₸',
      'time': 'Только что',
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('sl_platform_commission', totalCommissionNeon);
    return authorShare;
  }

  static Future<void> withdraw({
    required int neonAmount,
    required String bank,
    required String cardMask,
  }) async {
    totalCommissionNeon = (totalCommissionNeon - neonAmount).clamp(0, 999999999);
    ledger.insert(0, {
      'source': 'Вывод владельцу: $bank ($cardMask)',
      'amount': '-$neonAmount ⚡ NEON',
      'kzt': '${neonAmount * 5} ₸',
      'time': 'Только что',
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('sl_platform_commission', totalCommissionNeon);
  }
}
