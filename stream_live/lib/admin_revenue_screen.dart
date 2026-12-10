import 'package:flutter/material.dart';
import 'platform_revenue.dart';

class AdminRevenueScreen extends StatefulWidget {
  const AdminRevenueScreen({super.key});

  @override
  State<AdminRevenueScreen> createState() => _AdminRevenueScreenState();
}

class _AdminRevenueScreenState extends State<AdminRevenueScreen> {
  void _payoutPlatformRevenue() {
    final neon = PlatformRevenue.totalCommissionNeon;
    if (neon <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('На счёте комиссии пока 0 NEON')),
      );
      return;
    }
    final kzt = neon * 5;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF141620),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.amber, width: 0.8)),
        title: const Text('Вывод дохода платформы', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: Text(
          'Перевести накопленную комиссию $neon ⚡ NEON ($kzt ₸) на счёт владельца Stream Live?',
          style: const TextStyle(color: Colors.white70, fontSize: 13.5),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
            onPressed: () async {
              await PlatformRevenue.resetAfterPayout();
              if (mounted) setState(() {});
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Доход $kzt ₸ отправлен на счёт владельца!')),
                );
              }
            },
            child: const Text('Подтвердить вывод', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final neon = PlatformRevenue.totalCommissionNeon;
    final kzt = neon * 5;

    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Row(children: [
          Icon(Icons.workspace_premium_rounded, color: Colors.amber, size: 22),
          SizedBox(width: 8),
          Text('Доход платформы', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
        ]),
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF2B210B), Color(0xFF161824)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.amber.withOpacity(0.55)),
            ),
            child: Column(children: [
              const Text('Фонд комиссии Stream Live (20%)', style: TextStyle(color: Colors.amber, fontSize: 13, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('$neon ⚡ NEON', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Text('К выплате владельцу: $kzt,00 ₸', style: const TextStyle(color: Color(0xFF00E676), fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: _payoutPlatformRevenue,
                  icon: const Icon(Icons.account_balance_rounded, size: 20),
                  label: const Text('Вывести доход владельца', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          const Text('Распределение каждой сделки:', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF141622), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white10)),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(children: [
                  Text('80%', style: TextStyle(color: Color(0xFF00F0FF), fontSize: 18, fontWeight: FontWeight.w900)),
                  Text('Автору / Продавцу', style: TextStyle(color: Colors.white54, fontSize: 11)),
                ]),
                Column(children: [
                  Text('20%', style: TextStyle(color: Colors.amber, fontSize: 18, fontWeight: FontWeight.w900)),
                  Text('Комиссия Stream Live', style: TextStyle(color: Colors.white54, fontSize: 11)),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('Поступления от Гаремов и Эфиров:', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: PlatformRevenue.ledger.length,
              itemBuilder: (ctx, i) {
                final item = PlatformRevenue.ledger[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: const Color(0xFF141622), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white10)),
                  child: Row(children: [
                    const Icon(Icons.bolt_rounded, color: Colors.amber, size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(item['source']!, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
                        Text(item['time']!, style: const TextStyle(color: Colors.white38, fontSize: 11)),
                      ]),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text(item['amount']!, style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 12.5)),
                      Text(item['kzt']!, style: const TextStyle(color: Color(0xFF00E676), fontSize: 11)),
                    ]),
                  ]),
                );
              },
            ),
          ),
        ]),
      ),
    );
  }
}
