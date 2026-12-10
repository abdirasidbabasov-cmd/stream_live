import 'package:flutter/material.dart';
import 'platform_revenue.dart';

class WalletScreen extends StatefulWidget {
  final int bal;
  final Function(int delta) onBalanceChange;

  const WalletScreen({super.key, required this.bal, required this.onBalanceChange});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _hideBalance = false;
  late int _currentBal;

  final List<Map<String, String>> _history = [
    {'title': 'Приветственный бонус Stream Live', 'amount': '+1 000 ⚡ NEON', 'sub': '+5 000 ₸ • Зачислено', 'date': 'Сегодня'},
    {'title': 'Подарок в эфире (Роза)', 'amount': '-10 ⚡ NEON', 'sub': 'Потрачено в эфире', 'date': 'Вчера'},
  ];

  @override
  void initState() {
    super.initState();
    _currentBal = widget.bal;
  }

  Widget _neonCoinIcon({double size = 26}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF00F0FF), Color(0xFFFF2466)],
        ),
        boxShadow: [
          BoxShadow(color: const Color(0xFF00F0FF).withOpacity(0.45), blurRadius: 8),
        ],
      ),
      child: Center(
        child: Icon(Icons.bolt_rounded, color: Colors.white, size: size * 0.68),
      ),
    );
  }

  void _openTopUpSheet() {
    final packs = [
      {'neon': 200, 'kzt': 1000},
      {'neon': 1000, 'kzt': 5000},
      {'neon': 2000, 'kzt': 10000},
      {'neon': 5000, 'kzt': 25000},
    ];
    int selectedIdx = 1; // По умолчанию 1000 NEON (5000 ₸)
    int payMethod = 0; // 0 = Банковская карта, 1 = Мобильный номер
    final inputCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final selNeon = packs[selectedIdx]['neon']!;
          final selKzt = packs[selectedIdx]['kzt']!;
          final isReady = inputCtrl.text.trim().length >= 4;

          return Dialog(
            backgroundColor: const Color(0xFF141620),
            insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: const Color(0xFF00F0FF).withOpacity(0.55), width: 1.2),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  _neonCoinIcon(size: 26),
                  const SizedBox(width: 8),
                  const Text('Пополнение счёта', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: const Icon(Icons.close_rounded, color: Colors.white54, size: 22),
                  ),
                ]),
                const SizedBox(height: 4),
                const Text('Курс: 1 ⚡ NEON = 5 ₸', style: TextStyle(color: Color(0xFF00F0FF), fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 14),
                // Выбор пакета NEON (сетка 2x2)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: packs.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 2.05,
                  ),
                  itemBuilder: (c, i) {
                    final active = selectedIdx == i;
                    final n = packs[i]['neon']!;
                    final k = packs[i]['kzt']!;
                    return GestureDetector(
                      onTap: () => setModal(() => selectedIdx = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: active
                              ? const LinearGradient(colors: [Color(0xFF133342), Color(0xFF2B142C)])
                              : null,
                          color: active ? null : const Color(0xFF1B1E2C),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: active ? const Color(0xFF00F0FF) : Colors.white10,
                            width: active ? 1.4 : 1,
                          ),
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            _neonCoinIcon(size: 16),
                            const SizedBox(width: 4),
                            Text('$n NEON', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13.5)),
                          ]),
                          const SizedBox(height: 3),
                          Text('$k ₸', style: TextStyle(color: active ? const Color(0xFF00F0FF) : Colors.white60, fontWeight: FontWeight.bold, fontSize: 12)),
                        ]),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                const Text('Способ оплаты:', style: TextStyle(color: Colors.white70, fontSize: 12.5, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                // Переключатель: Банковская карта / Мобильный номер
                Row(children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setModal(() {
                        payMethod = 0;
                        inputCtrl.clear();
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: payMethod == 0 ? const Color(0xFFFF2466) : const Color(0xFF1B1E2C),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: payMethod == 0 ? Colors.white38 : Colors.white10),
                        ),
                        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.credit_card_rounded, color: Colors.white, size: 17),
                          SizedBox(width: 5),
                          Text('Банк. карта', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ]),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setModal(() {
                        payMethod = 1;
                        inputCtrl.clear();
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: payMethod == 1 ? const Color(0xFFFF2466) : const Color(0xFF1B1E2C),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: payMethod == 1 ? Colors.white38 : Colors.white10),
                        ),
                        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.phone_android_rounded, color: Colors.white, size: 17),
                          SizedBox(width: 5),
                          Text('Мобильный №', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                        ]),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                TextField(
                  controller: inputCtrl,
                  keyboardType: TextInputType.number,
                  onChanged: (val) => setModal(() {}),
                  style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: payMethod == 0
                        ? 'Номер карты (4400 •••• •••• ••••)'
                        : 'Номер телефона (+7 7XX XXX XX XX)',
                    hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                    prefixIcon: Icon(
                      payMethod == 0 ? Icons.credit_card_rounded : Icons.smartphone_rounded,
                      color: const Color(0xFF00F0FF),
                      size: 20,
                    ),
                    filled: true,
                    fillColor: const Color(0xFF1B1E2C),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isReady ? const Color(0xFF00F0FF) : Colors.white12,
                      foregroundColor: isReady ? Colors.black : Colors.white38,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
),
onPressed: !isReady
? null
: () {
final methodLabel = payMethod == 0 ? 'Банковская карта' : 'Мобильный номер';
final rawVal = inputCtrl.text.trim();
final mask = rawVal.length > 4 ? '***${rawVal.substring(rawVal.length - 4)}' : rawVal;
setState(() {
_currentBal += selNeon;
_history.insert(0, {
'title': 'Пополнение ($methodLabel $mask)',
'amount': '+$selNeon ⚡ NEON',
'sub': 'Оплачено $selKzt ₸',
'date': 'Только что',
});
});
widget.onBalanceChange(selNeon);
Navigator.pop(ctx);
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Счёт пополнен на +$selNeon ⚡ NEON ($selKzt ₸)!')),
);
},
child: Text(
isReady
? 'Оплатить $selKzt ₸ (+$selNeon NEON)'
: (payMethod == 0 ? 'Введите номер карты' : 'Введите номер телефона'),
style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
),
),
),
]),
),
);
},
),
);
}
void _openWithdrawSheet() {
final amountCtrl = TextEditingController(text: _currentBal >= 200 ? '200' : '$_currentBal');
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
final feeNeon = (rawNeon * 0.05).round();
final netNeon = rawNeon - feeNeon;
final kztPayout = netNeon * 5;
final isValid = rawNeon >= 100 && rawNeon <= _currentBal && cardCtrl.text.trim().length >= 4;
return Padding(
padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 20),
child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
Row(children: [
_neonCoinIcon(size: 24),
const SizedBox(width: 8),
const Text('Вывод средств', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
const Spacer(),
IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(ctx)),
]),
Text('Доступно: $_currentBal ⚡ NEON (≈ ${_currentBal * 5} ₸)', style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 12)),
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
color: active ? const Color(0xFFFF2466) : const Color(0xFF1C1F2E),
borderRadius: BorderRadius.circular(12),
border: Border.all(color: active ? Colors.white38 : Colors.white10),
),
child: Center(
child: Text(b, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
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
labelText: 'Сумма вывода (мин. 100 NEON)',
labelStyle: const TextStyle(color: Colors.white54, fontSize: 12.5),
suffixText: '⚡ NEON',
suffixStyle: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold),
filled: true,
fillColor: const Color(0xFF1C1F2E),
border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
),
),
const SizedBox(height: 8),
Row(children: [
_pctChip('25%', (_currentBal * 0.25).floor(), amountCtrl, () => setModal(() {})),
const SizedBox(width: 8),
_pctChip('50%', (_currentBal * 0.50).floor(), amountCtrl, () => setModal(() {})),
const SizedBox(width: 8),
_pctChip('ВСЕ (100%)', _currentBal, amountCtrl, () => setModal(() {})),
]),
const SizedBox(height: 12),
TextField(
controller: cardCtrl,
keyboardType: TextInputType.number,
onChanged: (val) => setModal(() {}),
style: const TextStyle(color: Colors.white, fontSize: 14),
decoration: InputDecoration(
hintText: selectedBank == 'Kaspi Gold' ? 'Номер телефона (+7...) или карты Kaspi' : 'Номер карты (4400 ....)',
hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
prefixIcon: const Icon(Icons.credit_card_rounded, color: Color(0xFF00F0FF), size: 20),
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
border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.35)),
),
child: Row(children: [
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
const Text('Итого к зачислению:', style: TextStyle(color: Colors.white60, fontSize: 12)),
const SizedBox(height: 2),
Text('Комиссия 5% ($feeNeon NEON) • Курс 1 NEON = 5 ₸', style: const TextStyle(color: Colors.amber, fontSize: 10.5)),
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
backgroundColor: isValid ? const Color(0xFF00F0FF) : Colors.white12,
foregroundColor: isValid ? Colors.black : Colors.white38,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
),
onPressed: !isValid
? null
: () async {
final shortCard = cardCtrl.text.trim();
final mask = shortCard.length > 4 ? '***${shortCard.substring(shortCard.length - 4)}' : shortCard;
setState(() {
_currentBal -= rawNeon;
_history.insert(0, {
'title': 'Вывод на $selectedBank ($mask)',
'amount': '-$rawNeon ⚡ NEON',
'sub': '$kztPayout ₸ (комиссия 5%: $feeNeon NEON)',
'date': 'Только что',
});
});
widget.onBalanceChange(-rawNeon);
if (feeNeon > 0) {
PlatformRevenue.totalCommissionNeon += feeNeon;
PlatformRevenue.ledger.insert(0, {
'source': 'Комиссия 5% с вывода ($selectedBank)',
'amount': '+$feeNeon ⚡ NEON',
'kzt': '+${feeNeon * 5} ₸',
'time': 'Только что',
});
}
Navigator.pop(ctx);
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Заявка на вывод $kztPayout ₸ ($selectedBank) принята!')),
);
},
child: Text(
rawNeon < 100
? 'Минимум для вывода 100 NEON (500 ₸)'
: (rawNeon > _currentBal ? 'Недостаточно NEON на балансе' : 'Вывести $kztPayout ₸ на $selectedBank'),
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
Widget _pctChip(String label, int val, TextEditingController ctrl, VoidCallback refresh) {
return Expanded(
child: GestureDetector(
onTap: () {
ctrl.text = '$val';
refresh();
},
child: Container(
padding: const EdgeInsets.symmetric(vertical: 6),
decoration: BoxDecoration(
color: Colors.white.withOpacity(0.06),
borderRadius: BorderRadius.circular(10),
border: Border.all(color: Colors.white12),
),
child: Center(child: Text(label, style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 11.5, fontWeight: FontWeight.bold))),
),
),
);
}
void _openHistorySheet() {
showModalBottomSheet(
context: context,
backgroundColor: const Color(0xFF141620),
shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
builder: (ctx) => Padding(
padding: const EdgeInsets.all(18),
child: Column(mainAxisSize: MainAxisSize.min, children: [
const Text('История операций', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
const SizedBox(height: 12),
..._history.map((h) => ListTile(
dense: true,
leading: _neonCoinIcon(size: 28),
title: Text(h['title']!, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600)),
subtitle: Text('${h['sub'] ?? ''} • ${h['date']}', style: const TextStyle(color: Colors.white54, fontSize: 11)),
trailing: Text(
h['amount']!,
style: TextStyle(
color: h['amount']!.startsWith('+') ? const Color(0xFF00E676) : const Color(0xFFFF2466),
fontWeight: FontWeight.bold,
),
),
)),
]),
),
);
}
Widget _toolTile(IconData icon, String title, Color accent, {bool badge = false, VoidCallback? onTap}) {
return GestureDetector(
onTap: onTap ?? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Раздел «$title» активен для NEON ⚡'))),
child: Container(
padding: const EdgeInsets.all(10),
decoration: BoxDecoration(
color: const Color(0xFF141622),
borderRadius: BorderRadius.circular(16),
border: Border.all(color: Colors.white10),
),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Stack(clipBehavior: Clip.none, children: [
Container(
padding: const EdgeInsets.all(10),
decoration: BoxDecoration(color: accent.withOpacity(0.16), borderRadius: BorderRadius.circular(12)),
child: Icon(icon, color: accent, size: 22),
),
if (badge)
Positioned(
top: -2,
right: -2,
child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFFF2466), shape: BoxShape.circle)),
),
]),
const SizedBox(height: 8),
Text(title, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600)),
],
),
),
);
}
@override
Widget build(BuildContext context) {
final kztTotal = _currentBal * 5;
return Scaffold(
backgroundColor: const Color(0xFF0B0C10),
appBar: AppBar(
backgroundColor: const Color(0xFF12141D),
elevation: 0,
leading: IconButton(
icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
onPressed: () => Navigator.pop(context),
),
centerTitle: true,
title: const Text('Кошелёк', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 19)),
actions: [
IconButton(icon: const Icon(Icons.history_rounded, color: Colors.white, size: 23), onPressed: _openHistorySheet),
],
),
body: SingleChildScrollView(
padding: const EdgeInsets.all(14),
child: Column(children: [
Container(
width: double.infinity,
padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
decoration: BoxDecoration(
gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF112936), Color(0xFF1D1128), Color(0xFF12141D)]),
borderRadius: BorderRadius.circular(22),
border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.45)),
),
child: Column(children: [
GestureDetector(
onTap: () => setState(() => _hideBalance = !_hideBalance),
child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
const Text('Общий баланс NEON', style: TextStyle(color: Colors.white70, fontSize: 13)),
const SizedBox(width: 6),
Icon(_hideBalance ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white54, size: 16),
]),
),
const SizedBox(height: 10),
Row(mainAxisAlignment: MainAxisAlignment.center, children: [
_neonCoinIcon(size: 32),
const SizedBox(width: 10),
Text(
_hideBalance ? '••••••' : '$_currentBal NEON',
style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 0.5),
),
]),
const SizedBox(height: 6),
Text(
_hideBalance ? '≈ •••• ₸' : '≈ $kztTotal,00 ₸  •  1 NEON = 5 ₸',
style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 12.5, fontWeight: FontWeight.w600),
),
const SizedBox(height: 16),
Row(children: [
Expanded(
child: SizedBox(
height: 44,
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFF00F0FF),
foregroundColor: Colors.black,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
),
onPressed: _openTopUpSheet,
icon: const Icon(Icons.add_circle_outline_rounded, size: 19),
label: const Text('Пополнить', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
),
),
),
const SizedBox(width: 10),
Expanded(
child: SizedBox(
height: 44,
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFFFF2466),
foregroundColor: Colors.white,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
),
onPressed: _openWithdrawSheet,
icon: const Icon(Icons.account_balance_rounded, size: 19),
label: const Text('Вывести ₸', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
),
),
),
]),
]),
),
const SizedBox(height: 12),
GestureDetector(
onTap: _openHistorySheet,
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
decoration: BoxDecoration(color: const Color(0xFF141622), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white10)),
child: Row(children: [
const Text('Транзакции', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
const Spacer(),
Text('$kztTotal ₸', style: const TextStyle(color: Color(0xFF00E676), fontSize: 12.5, fontWeight: FontWeight.bold)),
const SizedBox(width: 6),
const Icon(Icons.chevron_right_rounded, color: Colors.white54, size: 20),
]),
),
),
const SizedBox(height: 10),
Container(
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
gradient: const LinearGradient(colors: [Color(0xFF1D132B), Color(0xFF121C29)]),
borderRadius: BorderRadius.circular(16),
border: Border.all(color: const Color(0xFFFF2466).withOpacity(0.4)),
),
child: Row(children: [
const Expanded(
child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Text('STREAM LIVE FEST 2026 >', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
SizedBox(height: 4),
Text('Зарабатывайте NEON ⚡ за эфиры и меняйте на ₸', style: TextStyle(color: Colors.white60, fontSize: 12)),
]),
),
_neonCoinIcon(size: 44),
]),
),
const SizedBox(height: 12),
GridView.count(
shrinkWrap: true,
physics: const NeverScrollableScrollPhysics(),
crossAxisCount: 2,
mainAxisSpacing: 8,
crossAxisSpacing: 8,
childAspectRatio: 1.35,
children: [
_toolTile(Icons.bolt_rounded, 'Награды в эфирах', const Color(0xFF00F0FF)),
_toolTile(Icons.military_tech_rounded, 'Кампании', Colors.amber, badge: true),
],
),
const SizedBox(height: 20),
const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
Icon(Icons.verified_user_outlined, color: Colors.white38, size: 14),
SizedBox(width: 5),
Text('Защищено Stream Live', style: TextStyle(color: Colors.white38, fontSize: 11.5, fontWeight: FontWeight.bold)),
]),
const SizedBox(height: 4),
const Text(
'Пополнение и вывод NEON ⚡ выполняются по курсу 1 NEON = 5 ₸.',
textAlign: TextAlign.center,
style: TextStyle(color: Colors.white24, fontSize: 10.5),
),
]),
),
);
}
}
