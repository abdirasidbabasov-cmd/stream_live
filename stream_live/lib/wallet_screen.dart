import 'package:flutter/material.dart';

class WalletScreen extends StatefulWidget {
  final int bal; // Баланс в NEON (1 NEON = 5 ₸)
  final Function(int amount) onTopUp;

  const WalletScreen({super.key, required this.bal, required this.onTopUp});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _hideBalance = false;
  late int _currentBal;

  final List<Map<String, String>> _history = [
    {'title': 'Приветственный бонус Stream Live', 'amount': '+1 000 ⚡ NEON', 'date': 'Сегодня'},
    {'title': 'Подарок в эфире (Роза)', 'amount': '-10 ⚡ NEON', 'date': 'Вчера'},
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
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141620),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(18),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _neonCoinIcon(size: 24),
            const SizedBox(width: 8),
            const Text('Приобрести NEON', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 6),
          const Text('Официальный курс: 1 ⚡ NEON = 5 ₸', style: TextStyle(color: Color(0xFF00F0FF), fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: packs.map((p) {
              final n = p['neon']!;
              final k = p['kzt']!;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _currentBal += n;
                    _history.insert(0, {'title': 'Покупка пакетов ($k ₸)', 'amount': '+$n ⚡ NEON', 'date': 'Только что'});
                  });
                  widget.onTopUp(n);
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Зачислено +$n ⚡ NEON! Баланс: $_currentBal ⚡')),
                  );
                },
                child: Container(
                  width: 145,
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1D2B),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.5)),
                  ),
                  child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      _neonCoinIcon(size: 20),
                      const SizedBox(width: 6),
                      Text('$n NEON', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                    ]),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF2466).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('$k ₸', style: const TextStyle(color: Color(0xFFFF5277), fontWeight: FontWeight.bold, fontSize: 12.5)),
                    ),
                  ]),
                ),
              );
            }).toList(),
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
          const Text('История операций NEON', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 12),
          ..._history.map((h) => ListTile(
            dense: true,
            leading: _neonCoinIcon(size: 28),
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
        SnackBar(content: Text('Раздел «$title» активен для валюты NEON ⚡')),
      ),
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
          IconButton(
            icon: const Icon(Icons.history_rounded, color: Colors.white, size: 23),
            onPressed: _openHistorySheet,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          // Верхний неоновый блок баланса NEON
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
]),
),
const SizedBox(height: 12),
// Карточка Монеты NEON + Приобрести NEON
Container(
padding: const EdgeInsets.all(16),
decoration: BoxDecoration(
color: const Color(0xFF141622),
borderRadius: BorderRadius.circular(18),
border: Border.all(color: Colors.white10),
),
child: Row(children: [
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Row(children: [
_neonCoinIcon(size: 18),
const SizedBox(width: 6),
const Text('Монеты NEON', style: TextStyle(color: Colors.white70, fontSize: 13)),
]),
const SizedBox(height: 6),
Text('$_currentBal ⚡', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
]),
const Spacer(),
GestureDetector(
onTap: _openTopUpSheet,
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
decoration: BoxDecoration(
gradient: const LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)]),
borderRadius: BorderRadius.circular(14),
),
child: const Text('Пополнить NEON →', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12.5)),
),
),
]),
),
const SizedBox(height: 10),
// Карточка Транзакции / Обмен NEON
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
Text('Обмен: $kztTotal ₸', style: const TextStyle(color: Colors.white54, fontSize: 12)),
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
Text('Зарабатывайте NEON ⚡ за эфиры и квесты', style: TextStyle(color: Colors.white60, fontSize: 12)),
]),
),
_neonCoinIcon(size: 44),
]),
),
const SizedBox(height: 12),
GridView.count(
shrinkWrap: true,
physics: const NeverScrollableScrollPhysics(),
crossAxisCount: 3,
mainAxisSpacing: 8,
crossAxisSpacing: 8,
childAspectRatio: 0.92,
children: [
_toolTile(Icons.bolt_rounded, 'Награды NEON в эфирах', const Color(0xFF00F0FF)),
_toolTile(Icons.bar_chart_rounded, 'Монетизация', const Color(0xFFFF2466)),
_toolTile(Icons.military_tech_rounded, 'Кампании', Colors.amber, badge: true),
_toolTile(Icons.workspace_premium_rounded, 'Суперподписка', const Color(0xFFAB47BC)),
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
'Монеты NEON ⚡ используются для подарков и активности внутри Stream Live.',
textAlign: TextAlign.center,
style: TextStyle(color: Colors.white24, fontSize: 10.5),
),
]),
),
);
}
}
