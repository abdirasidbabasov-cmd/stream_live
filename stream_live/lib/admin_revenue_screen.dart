import 'package:flutter/material.dart';
import 'platform_revenue.dart';

class AdminRevenueScreen extends StatefulWidget {
  const AdminRevenueScreen({super.key});

  @override
  State<AdminRevenueScreen> createState() => _AdminRevenueScreenState();
}

class _AdminRevenueScreenState extends State<AdminRevenueScreen> {
  void _openOwnerWithdrawSheet() {
    final maxNeon = PlatformRevenue.totalCommissionNeon;
    if (maxNeon <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('На счёте комиссии пока 0 ⚡ NEON')),
      );
      return;
    }

    final amountCtrl = TextEditingController(text: '$maxNeon');
    final cardCtrl = TextEditingController();
    String selectedBank = 'Kaspi Gold';
    final banks = ['Kaspi Gold', 'Halyk Bank', 'Visa / Mastercard'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF141620),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final rawNeon = int.tryParse(amountCtrl.text.trim()) ?? 0;
          final kztPayout = rawNeon * 5;
          final isValid = rawNeon > 0 && rawNeon <= maxNeon && cardCtrl.text.trim().length >= 4;

          return Padding(
            padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.account_balance_rounded, color: Colors.amber, size: 22),
                const SizedBox(width: 8),
                const Text('Вывод дохода владельца', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(ctx)),
              ]),
              Text('Доступно: $maxNeon ⚡ NEON (≈ ${maxNeon * 5} ₸)', style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.w600)),
              const SizedBox(height: 14),
              Row(
                children: banks.map((b) {
                  final active = selectedBank == b;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setModal(() => selectedBank = b),
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: active ? Colors.amber : const Color(0xFF1C1F2E),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: active ? Colors.white38 : Colors.white10),
                        ),
                        child: Center(
                          child: Text(
                            b,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: active ? Colors.black : Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                onChanged: (val) => setModal(() {}),
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  labelText: 'Сумма вывода (NEON)',
                  labelStyle: const TextStyle(color: Colors.white54, fontSize: 12.5),
                  suffixText: '⚡ NEON',
                  suffixStyle: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                  filled: true,
                  fillColor: const Color(0xFF1C1F2E),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      amountCtrl.text = '${(maxNeon * 0.5).ceil()}';
                      setModal(() {});
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white12)),
                      child: const Center(child: Text('50%', style: TextStyle(color: Colors.amber, fontSize: 11.5, fontWeight: FontWeight.bold))),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      amountCtrl.text = '$maxNeon';
                      setModal(() {});
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white12)),
                      child: const Center(child: Text('ВСЯ СУММА (100%)', style: TextStyle(color: Colors.amber, fontSize: 11.5, fontWeight: FontWeight.bold))),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              TextField(
                controller: cardCtrl,
                keyboardType: TextInputType.number,
                onChanged: (val) => setModal(() {}),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                decoration: InputDecoration(
                  hintText: selectedBank == 'Kaspi Gold' ? 'Номер банковской карты или телефон Kaspi' : 'Номер банковской карты (4400 ....)',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                  prefixIcon: const Icon(Icons.credit_card_rounded, color: Colors.amber, size: 20),
                  filled: true,
                  fillColor: const Color(0xFF1C1F2E),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF10131C),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.amber.withOpacity(0.45)),
                ),
                child: Row(children: [
                  const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Сумма к зачислению:', style: TextStyle(color: Colors.white60, fontSize: 12)),
                    SizedBox(height: 2),
                    Text('Курс: 1 NEON = 5 ₸ • Без комиссии', style: TextStyle(color: Colors.white38, fontSize: 10.5)),
                  ]),
                  const Spacer(),
                  Text('$kztPayout,00 ₸', style: const TextStyle(color: Color(0xFF00E676), fontSize: 20, fontWeight: FontWeight.w900)),
                ]),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isValid ? Colors.amber : Colors.white12,
                    foregroundColor: isValid ? Colors.black : Colors.white38,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
),
onPressed: !isValid
? null
: () async {
final rawCard = cardCtrl.text.trim();
final mask = rawCard.length > 4 ? '***${rawCard.substring(rawCard.length - 4)}' : rawCard;
await PlatformRevenue.withdraw(neonAmount: rawNeon, bank: selectedBank, cardMask: mask);
if (mounted) setState(() {});
if (ctx.mounted) Navigator.pop(ctx);
if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Перевод $kztPayout ₸ на $selectedBank ($mask) оформлен!')),
);
}
},
child: Text(
rawNeon <= 0 || rawNeon > maxNeon
? 'Проверьте сумму вывода'
: (cardCtrl.text.trim().length < 4 ? 'Введите номер банковской карты' : 'Перевести $kztPayout ₸ на карту'),
style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
),
),
),
]),
);
},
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
onPressed: _openOwnerWithdrawSheet,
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
const Text('История начислений и выводов:', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
Expanded(
child: ListView.builder(
itemCount: PlatformRevenue.ledger.length,
itemBuilder: (ctx, i) {
final item = PlatformRevenue.ledger[i];
final isOut = item['amount']!.startsWith('-');
return Container(
margin: const EdgeInsets.only(bottom: 8),
padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
decoration: BoxDecoration(color: const Color(0xFF141622), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white10)),
child: Row(children: [
Icon(isOut ? Icons.account_balance_wallet_rounded : Icons.bolt_rounded, color: isOut ? const Color(0xFFFF2466) : Colors.amber, size: 22),
const SizedBox(width: 10),
Expanded(
child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Text(item['source']!, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
Text(item['time']!, style: const TextStyle(color: Colors.white38, fontSize: 11)),
]),
),
Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
Text(item['amount']!, style: TextStyle(color: isOut ? const Color(0xFFFF5277) : Colors.amber, fontWeight: FontWeight.bold, fontSize: 12.5)),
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
