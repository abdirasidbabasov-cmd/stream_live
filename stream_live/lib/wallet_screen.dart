import 'package:flutter/material.dart';

class WalletScreen extends StatefulWidget {
  final int bal;
  final Function(int amount) onTopUp;

  const WalletScreen({super.key, required this.bal, required this.onTopUp});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _hideBalance = false;
  late int _currentBal;

  final List<Map<String, String>> _history = [
    {'title': 'Приветственный бонус Stream Live', 'amount': '+5 000 ₸', 'date': 'Сегодня'},
    {'title': 'Подарок в эфире (Роза)', 'amount': '-50 ₸', 'date': 'Вчера'},
  ];

  @override
  void initState() {
    super.initState();
    _currentBal = widget.bal;
  }

  void _openTopUpSheet() {
    final packs = [1000, 5000, 10000, 25000];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141620),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Приобрести Монеты (KZT)', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          const Text('Выберите пакет для пополнения баланса эфиров', style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: packs.map((p) => GestureDetector(
              onTap: () {
                setState(() {
                  _currentBal += p;
                  _history.insert(0, {'title': 'Пополнение монет', 'amount': '+$p ₸', 'date': 'Только что'});
                });
                widget.onTopUp(p);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Зачислено +$p ₸! Баланс: $_currentBal ₸')),
                );
              },
              child: Container(
                width: 105,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D2B),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.5)),
                ),
                child: Column(children: [
                  const Icon(Icons.monetization_on_rounded, color: Colors.amber, size: 22),
                  const SizedBox(height: 4),
                  Text('+$p ₸', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
                ]),
              ),
            )).toList(),
          ),
          const SizedBox(height: 12),
        ]),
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
          const Text('История транзакций', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          ..._history.map((h) => ListTile(
            dense: true,
            leading: const Icon(Icons.swap_horiz_rounded, color: Color(0xFF00F0FF)),
            title: Text(h['title']!, style: const TextStyle(color: Colors.white, fontSize: 13.5)),
            subtitle: Text(h['date']!, style: const TextStyle(color: Colors.white38, fontSize: 11)),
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

  Widget _toolTile(IconData icon, String title, Color accent, {bool badge = false}) {
    return GestureDetector(
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Раздел «$title» готов к работе в Stream Live')),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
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
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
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
            Text(
              title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usdApprox = (_currentBal / 500).toStringAsFixed(2);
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
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white, size: 22),
            onPressed: _openHistorySheet,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          // Верхний неоновый блок баланса KZT
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF112936), Color(0xFF1D1128), Color(0xFF12141D)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.4)),
            ),
            child: Column(children: [
              GestureDetector(
                onTap: () => setState(() => _hideBalance = !_hideBalance),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text('Ожидаемый баланс KZT', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(width: 6),
                  Icon(_hideBalance ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white54, size: 16),
                ]),
              ),
              const SizedBox(height: 8),
              Text(
                _hideBalance ? '•••••• ₸' : '$_currentBal,00 ₸ >',
                style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 0.5),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          // Карточка Монеты + Приобрести Монеты
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF141622),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.monetization_on_rounded, color: Colors.amber, size: 18),
                  SizedBox(width: 6),
                  Text('Монеты', style: TextStyle(color: Colors.white70, fontSize: 13)),
                ]),
                const SizedBox(height: 6),
                Text('$_currentBal', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              ]),
              const Spacer(),
              GestureDetector(
                onTap: _openTopUpSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)]),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text('Приобрести Монеты →', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12.5)),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          // Карточка Транзакции / Обмен Монет
          GestureDetector(
            onTap: _openHistorySheet,
            child: Container(
padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
decoration: BoxDecoration(
color: const Color(0xFF141622),
borderRadius: BorderRadius.circular(16),
border: Border.all(color: Colors.white10),
),
child: Row(children: [
const Text('Транзакции', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
const Spacer(),
Text('Обмен Монет: $usdApprox USD', style: const TextStyle(color: Colors.white54, fontSize: 12)),
const SizedBox(width: 6),
Container(width: 7, height: 7, decoration: const BoxDecoration(color: Color(0xFFFF2466), shape: BoxShape.circle)),
const SizedBox(width: 4),
const Icon(Icons.chevron_right_rounded, color: Colors.white54, size: 20),
]),
),
),
const SizedBox(height: 10),
// Баннер STREAM LIVE FEST 2026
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
Text('Награды за ежедневные квесты и эфиры', style: TextStyle(color: Colors.white60, fontSize: 12)),
]),
),
Container(
width: 46,
height: 46,
decoration: BoxDecoration(
shape: BoxShape.circle,
gradient: const LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)]),
),
child: const Center(child: Text('SL', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16))),
),
]),
),
const SizedBox(height: 12),
// Сетка 4 инструментов монетизации
GridView.count(
shrinkWrap: true,
physics: const NeverScrollableScrollPhysics(),
crossAxisCount: 3,
mainAxisSpacing: 8,
crossAxisSpacing: 8,
childAspectRatio: 0.92,
children: [
_toolTile(Icons.attach_money_rounded, 'Награды из прямых...', const Color(0xFF00F0FF)),
_toolTile(Icons.bar_chart_rounded, 'Монетизация', const Color(0xFFFF2466)),
_toolTile(Icons.military_tech_rounded, 'Кампании', Colors.amber, badge: true),
_toolTile(Icons.workspace_premium_rounded, 'Управление суперподп...', const Color(0xFFAB47BC)),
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
'Кошелёк используется для подарков и активности внутри Stream Live.',
textAlign: TextAlign.center,
style: TextStyle(color: Colors.white24, fontSize: 10.5),
),
]),
),
);
}
}
