import 'package:flutter/material.dart';

class LiveBattleScreen extends StatefulWidget {
  final String title;
  final int bal;
  final Function(int cost) onSpend;
  final VoidCallback onClose;

  const LiveBattleScreen({
    super.key,
    required this.title,
    required this.bal,
    required this.onSpend,
    required this.onClose,
  });

  @override
  State<LiveBattleScreen> createState() => _LiveBattleScreenState();
}

class _LiveBattleScreenState extends State<LiveBattleScreen> {
  bool _isPkBattle = false;
  bool _x3Active = true;
  int _leftScore = 3077, _rightScore = 4448, _galleryCount = 0;
  final _msgCtrl = TextEditingController();

  final List<Map<String, dynamic>> _chat = [
    {'user': 'shodiyorabsadikovs', 'text': 'privet krasavitsa', 'join': false, 'c': const Color(0xFF455A64)},
    {'user': 'Нурик 65', 'text': '😍❤️', 'join': false, 'c': const Color(0xFF6D4C41)},
    {'user': 'shodiyorabsadikovs', 'text': 'atkuda vi', 'join': false, 'c': const Color(0xFF455A64)},
    {'user': 'Руслан', 'text': 'теперь с нами', 'join': true, 'c': const Color(0xFF1B5E20)},
  ];

  void _sendGift(String name, int cost, int pts) {
    if (widget.bal < cost) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Недостаточно ₸! Пополните баланс в Профиле.')));
      return;
    }
    widget.onSpend(cost);
    final gained = (_isPkBattle && _x3Active) ? pts * 3 : pts;
    setState(() {
      if (_isPkBattle) _leftScore += gained;
      if (_galleryCount < 14) _galleryCount++;
      _chat.add({'user': 'A.B', 'text': 'отправил(-а) Подарок «$name»', 'join': true, 'c': const Color(0xFFD4AF37)});
    });
  }

  void _openGifts() {
    final gifts = [
      {'name': 'Роза 🌹', 'cost': 50, 'pts': 100},
      {'name': 'Сердце 💖', 'cost': 200, 'pts': 500},
      {'name': 'Корона 👑', 'cost': 500, 'pts': 1500},
      {'name': 'Спорткар 🏎️', 'cost': 1500, 'pts': 5000},
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1C),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Подарки • Баланс: ${widget.bal} ₸', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: gifts.map((g) => GestureDetector(
              onTap: () { Navigator.pop(ctx); _sendGift(g['name'] as String, g['cost'] as int, g['pts'] as int); },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
                child: Column(children: [
                  Text(g['name'] as String, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('${g['cost']} ₸', style: const TextStyle(color: Colors.amber, fontSize: 11)),
                ]),
              ),
            )).toList(),
          ),
        ]),
      ),
    );
  }

  Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(14)),
    child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
  );

  @override
  Widget build(BuildContext context) {
    final total = (_leftScore + _rightScore).clamp(1, 9999999);
    final ratio = (_leftScore / total).clamp(0.15, 0.85);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3E2723), Color(0xFF1C1C1E), Colors.black]),
        ),
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 8, 4),
              child: Row(children: [
                const CircleAvatar(radius: 17, backgroundColor: Color(0xFF111111), child: Text('AB', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 11, fontWeight: FontWeight.bold))),
                const SizedBox(width: 8),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                  const Text('♥ 2.8K', style: TextStyle(color: Colors.white70, fontSize: 11)),
                ]),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: const Color(0xFFFE2C55), borderRadius: BorderRadius.circular(16)),
                  child: const Text('+ Подписаться', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(12)),
                  child: const Text('167', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
                IconButton(icon: const Icon(Icons.close, color: Colors.white, size: 22), onPressed: widget.onClose),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(children: [
                _pill('🔥 Ежедневный рейтинг'),
                const Spacer(),
                _pill('Галерея  $_galleryCount/14'),
                const SizedBox(width: 6),
                _pill('Путь к милли...'),
              ]),
            ),
            if (_isPkBattle) ...[
              const SizedBox(height: 6),
              SizedBox(
                height: 22,
                child: Row(children: [
                  Expanded(
                    flex: (ratio * 100).round(),
                    child: Container(color: const Color(0xFFFE2C55), padding: const EdgeInsets.only(left: 10), alignment: Alignment.centerLeft, child: Text('$_leftScore', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12))),
                  ),
                  Expanded(
                    flex: ((1 - ratio) * 100).round(),
                    child: Container(color: const Color(0xFF1E88E5), padding: const EdgeInsets.only(right: 10), alignment: Alignment.centerRight, child: Text('$_rightScore', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12))),
                  ),
                ]),
              ),
              SizedBox(
                height: 230,
                child: Row(children: [
                  Expanded(child: Container(color: const Color(0xFF263238), child: const Center(child: Text('A.B (Вы)', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))))),
                  Expanded(child: Container(color: const Color(0xFF4A148C), child: const Center(child: Text('RAFA... +', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))))),
                ]),
              ),
              GestureDetector(
                onTap: () => setState(() => _x3Active = !_x3Active),
                child: Container(
                  margin: const EdgeInsets.only(top: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFF4A1525), borderRadius: BorderRadius.circular(14)),
                  child: Text(_x3Active ? 'x3 подарочных очков  |  17 с.' : 'Обычный режим (x1)', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ),
            ] else
              const Expanded(
                child: Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    CircleAvatar(radius: 42, backgroundColor: Color(0xFF111111), child: Text('AB', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 26, fontWeight: FontWeight.bold))),
                    SizedBox(height: 8),
                    Text('Прямой эфир • Нажмите ⚡ внизу для батла', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  ]),
                ),
              ),
            if (_isPkBattle) const Spacer(),
            SizedBox(
              height: 155,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _chat.length,
                itemBuilder: (_, i) {
                  final m = _chat[i];
                  if (m['join'] == true) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(14)),
                      child: Text('👋  ${m['user']} ${m['text']}', style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
import 'package:flutter/material.dart';

class LiveBattleScreen extends StatefulWidget {
  final String title;
  final int bal;
  final Function(int cost) onSpend;
  final VoidCallback onClose;

  const LiveBattleScreen({super.key, required this.title, required this.bal, required this.onSpend, required this.onClose});

  @override
  State<LiveBattleScreen> createState() => _LiveBattleScreenState();
}

class _LiveBattleScreenState extends State<LiveBattleScreen> {
  bool _isPkBattle = false, _x3Active = true;
  int _leftScore = 3077, _rightScore = 4448, _galleryCount = 0;
  final _msgCtrl = TextEditingController();

  final List<Map<String, dynamic>> _chat = [
    {'user': 'shodiyorabsadikovs', 'text': 'privet krasavitsa', 'join': false, 'c': const Color(0xFF455A64)},
    {'user': 'Нурик 65', 'text': '😍❤️', 'join': false, 'c': const Color(0xFF6D4C41)},
    {'user': 'shodiyorabsadikovs', 'text': 'atkuda vi', 'join': false, 'c': const Color(0xFF455A64)},
    {'user': 'Руслан', 'text': 'теперь с нами', 'join': true, 'c': const Color(0xFF1B5E20)},
  ];

  void _sendGift(String name, int cost, int pts) {
    if (widget.bal < cost) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Недостаточно ₸! Пополните баланс в Профиле.')));
      return;
    }
    widget.onSpend(cost);
    final gained = (_isPkBattle && _x3Active) ? pts * 3 : pts;
    setState(() {
      if (_isPkBattle) _leftScore += gained;
      if (_galleryCount < 14) _galleryCount++;
      _chat.add({'user': 'A.B', 'text': 'отправил(-а) Подарок «$name»', 'join': true, 'c': const Color(0xFFD4AF37)});
    });
  }

  void _openGifts() {
    final gifts = [
      {'name': 'Роза 🌹', 'cost': 50, 'pts': 100},
      {'name': 'Сердце 💖', 'cost': 200, 'pts': 500},
      {'name': 'Корона 👑', 'cost': 500, 'pts': 1500},
      {'name': 'Спорткар 🏎️', 'cost': 1500, 'pts': 5000},
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1C),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Подарки • Баланс: ${widget.bal} ₸', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: gifts.map((g) => GestureDetector(
              onTap: () { Navigator.pop(ctx); _sendGift(g['name'] as String, g['cost'] as int, g['pts'] as int); },
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
                child: Column(children: [
                  Text(g['name'] as String, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('${g['cost']} ₸', style: const TextStyle(color: Colors.amber, fontSize: 11)),
                ]),
              ),
            )).toList(),
          ),
        ]),
      ),
    );
  }

  Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(14)),
    child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
  );

  @override
  Widget build(BuildContext context) {
    final total = (_leftScore + _rightScore).clamp(1, 9999999);
    final ratio = (_leftScore / total).clamp(0.15, 0.85);
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3E2723), Color(0xFF1C1C1E), Colors.black])),
        child: SafeArea(child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 8, 4),
            child: Row(children: [
              const CircleAvatar(radius: 17, backgroundColor: Color(0xFF111111), child: Text('AB', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 11, fontWeight: FontWeight.bold))),
              const SizedBox(width: 8),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)), const Text('♥ 2.8K', style: TextStyle(color: Colors.white70, fontSize: 11))]),
              const SizedBox(width: 8),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFFE2C55), borderRadius: BorderRadius.circular(16)), child: const Text('+ Подписаться', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
              const Spacer(),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(12)), child: const Text('167', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
              IconButton(icon: const Icon(Icons.close, color: Colors.white, size: 22), onPressed: widget.onClose),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(children: [_pill('🔥 Ежедневный рейтинг'), const Spacer(), _pill('Галерея  $_galleryCount/14'), const SizedBox(width: 6), _pill('Путь к милли...')]),
          ),
          if (_isPkBattle) ...[
            const SizedBox(height: 6),
            SizedBox(height: 22, child: Row(children: [
              Expanded(flex: (ratio * 100).round(), child: Container(color: const Color(0xFFFE2C55), padding: const EdgeInsets.only(left: 10), alignment: Alignment.centerLeft, child: Text('$_leftScore', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)))),
              Expanded(flex: ((1 - ratio) * 100).round(), child: Container(color: const Color(0xFF1E88E5), padding: const EdgeInsets.only(right: 10), alignment: Alignment.centerRight, child: Text('$_rightScore', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)))),
            ])),
            SizedBox(height: 230, child: Row(children: [
              Expanded(child: Container(color: const Color(0xFF263238), child: const Center(child: Text('A.B (Вы)', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))))),
              Expanded(child: Container(color: const Color(0xFF4A148C), child: const Center(child: Text('RAFA... +', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))))),
            ])),
            GestureDetector(
              onTap: () => setState(() => _x3Active = !_x3Active),
              child: Container(margin: const EdgeInsets.only(top: 6), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: const Color(0xFF4A1525), borderRadius: BorderRadius.circular(14)), child: Text(_x3Active ? 'x3 подарочных очков  |  17 с.' : 'Обычный режим (x1)', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
            ),
          ] else
            const Expanded(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              CircleAvatar(radius: 42, backgroundColor: Color(0xFF111111), child: Text('AB', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 26, fontWeight: FontWeight.bold))),
              SizedBox(height: 8),
              Text('Прямой эфир • Нажмите ⚡ внизу для батла', style: TextStyle(color: Colors.white54, fontSize: 12)),
            ]))),
          if (_isPkBattle) const Spacer(),
          SizedBox(
            height: 155,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: _chat.length,
              itemBuilder: (_, i) {
                final m = _chat[i];
                if (m['join'] == true) {
                  return Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(14)), child: Text('👋  ${m['user']} ${m['text']}', style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)));
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    CircleAvatar(radius: 13, backgroundColor: m['c'] as Color, child: Text((m['user'] as String).toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
                    const SizedBox(width: 8),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m['user'], style: const TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w600)), Text(m['text'], style: const TextStyle(color: Colors.white, fontSize: 13))])),
                  ]),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
            child: Row(children: [
