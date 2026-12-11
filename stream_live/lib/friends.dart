import 'package:flutter/material.dart';
import 'platform_revenue.dart';

class FriendsTab extends StatefulWidget {
  final int bal;
  final List<Map<String, dynamic>> harem;
  final VoidCallback onBuyHarem;

  const FriendsTab({
    super.key,
    required this.bal,
    required this.harem,
    required this.onBuyHarem,
  });

  @override
  State<FriendsTab> createState() => _FriendsTabState();
}

class _FriendsTabState extends State<FriendsTab> {
  final _searchCtrl = TextEditingController();
  int _filterIdx = 0; // 0 = Все, 1 = LIVE, 2 = Алматы, 3 = ТОП
  final Set<String> _followed = {'@shaxhnoza_live'};

  final List<Map<String, dynamic>> _people = [
    {
      'name': 'Шахноза',
      'nick': '@shaxhnoza_live',
      'age': '22',
      'city': 'Алматы',
      'bio': 'Веду вечерние эфиры и PK-батлы 🔥',
      'live': true,
      'top': true,
      'price': 500,
      'c': const Color(0xFF00796B),
    },
    {
      'name': 'Айгерим',
      'nick': '@aigerim_vip',
      'age': '23',
      'city': 'Астана',
      'bio': 'Музыка, авто и ночные стримы 🎶✨',
      'live': false,
      'top': true,
      'price': 500,
      'c': const Color(0xFF880E4F),
    },
    {
      'name': 'Мадина',
      'nick': '@madina_almaty',
      'age': '21',
      'city': 'Алматы',
      'bio': 'Танцы и общение с подписчиками 💃',
      'live': true,
      'top': false,
      'price': 500,
      'c': const Color(0xFF4A148C),
    },
    {
      'name': 'Диана',
      'nick': '@diana_kz',
      'age': '24',
      'city': 'Алматы',
      'bio': 'Путешествия и лайфстайл ✈️',
      'live': false,
      'top': false,
      'price': 500,
      'c': const Color(0xFF1565C0),
    },
    {
      'name': 'Болексын',
      'nick': '@boleksyn_pro',
      'age': '25',
      'city': 'Шымкент',
      'bio': 'Юмор, челленджи и розыгрыши 🚀',
      'live': true,
      'top': true,
      'price': 500,
      'c': const Color(0xFF2E7D32),
    },
    {
      'name': 'Наргиз',
      'nick': '@nargiz_star',
      'age': '20',
      'city': 'Алматы',
      'bio': 'Люблю кофе и живое общение ☕❤️',
      'live': false,
      'top': true,
      'price': 500,
      'c': const Color(0xFFD84315),
    },
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _buyToHarem(Map<String, dynamic> person) {
    final nick = person['nick'] as String;
    final already = widget.harem.any((h) => (h['name'] ?? '').toString().toLowerCase() == nick.toLowerCase());
    if (already) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$nick уже находится в вашем Гареме!')),
      );
      return;
    }

    const cost = 500;
    if (widget.bal < cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Недостаточно NEON ⚡ (нужно 500 NEON). Пополните в Кошельке!')),
      );
      return;
    }

    widget.onBuyHarem();
    // Заменяем шаблонный элемент, добавленный в main.dart, на реальную выбранную анкету
    if (widget.harem.isNotEmpty) {
      widget.harem.last['name'] = nick;
      widget.harem.last['role'] = 'Фаворит 💎';
      widget.harem.last['age'] = person['age'];
      widget.harem.last['city'] = person['city'];
    }
    PlatformRevenue.recordTransaction(title: 'Покупка в Гарем ($nick)', totalNeon: cost);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${person['name']} ($nick) добавлена в ваш Гарем за 500 ⚡ NEON!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['Все', '• LIVE', 'Алматы', 'ТОП 🔥'];
    final q = _searchCtrl.text.trim().toLowerCase();

    final list = _people.where((p) {
      if (_filterIdx == 1 && p['live'] != true) return false;
      if (_filterIdx == 2 && p['city'] != 'Алматы') return false;
      if (_filterIdx == 3 && p['top'] != true) return false;
      if (q.isEmpty) return true;
      return (p['name'] as String).toLowerCase().contains(q) ||
          (p['nick'] as String).toLowerCase().contains(q) ||
          (p['city'] as String).toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),
      body: SafeArea(
        child: Column(
          children: [
            // Неоновая верхняя шапка
            Container(
              margin: const EdgeInsets.fromLTRB(10, 6, 10, 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF12141D),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.35)),
              ),
              child: Row(children: [
                const Text('Люди', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0xFFFF2466).withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                  child: Text('${list.length}', style: const TextStyle(color: Color(0xFFFF5277), fontSize: 11.5, fontWeight: FontWeight.bold)),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1D2B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.4)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.bolt_rounded, color: Color(0xFF00F0FF), size: 16),
                    const SizedBox(width: 3),
                    Text('${widget.bal} NEON', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ]),
                ),
              ]),
            ),
            // Поле поиска
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (val) => setState(() {}),
                style: const TextStyle(color: Colors.white, fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: 'Поиск людей по имени, нику или городу...',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                  prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF00F0FF), size: 20),
                  suffixIcon: q.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
                          onPressed: () => setState(() => _searchCtrl.clear()),
                        )
                      : null,
                  filled: true,
                  fillColor: const Color(0xFF141622),
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Капсулы фильтров
            SizedBox(
              height: 36,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: filters.length,
                itemBuilder: (ctx, i) {
                  final active = _filterIdx == i;
                  return GestureDetector(
                    onTap: () => setState(() => _filterIdx = i),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        gradient: active ? const LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)]) : null,
                        color: active ? null : const Color(0xFF141622),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: active ? Colors.transparent : Colors.white12),
                      ),
                      child: Text(
                        filters[i],
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            // Сетка карточек людей (2 колонки)
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 95),
                itemCount: list.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (ctx, i) {
                  final p = list[i];
                  final nick = p['nick'] as String;
                  final isLive = p['live'] == true;
                  final isSub = _followed.contains(nick);
                  final inHarem = widget.harem.any((h) => (h['name'] ?? '').toString().toLowerCase() == nick.toLowerCase());
                  final initials = (p['name'] as String).substring(0, 2).toUpperCase();

                  return Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
color: const Color(0xFF141622),
borderRadius: BorderRadius.circular(18),
border: Border.all(
color: isLive ? const Color(0xFFFF2466).withOpacity(0.65) : const Color(0xFF00F0FF).withOpacity(0.28),
width: 1.2,
),
),
child: Column(
children: [
Row(children: [
if (isLive)
Container(
padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
decoration: BoxDecoration(color: const Color(0xFFFF2466), borderRadius: BorderRadius.circular(6)),
child: const Text('• LIVE', style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w900)),
)
else
const Text('В сети', style: TextStyle(color: Color(0xFF00E676), fontSize: 10, fontWeight: FontWeight.w600)),
const Spacer(),
Text('${p['city']}, ${p['age']}', style: const TextStyle(color: Colors.white54, fontSize: 10.5)),
]),
const SizedBox(height: 8),
Container(
padding: const EdgeInsets.all(2.5),
decoration: const BoxDecoration(
shape: BoxShape.circle,
gradient: LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)]),
),
child: CircleAvatar(
radius: 26,
backgroundColor: p['c'] as Color,
child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
),
),
const SizedBox(height: 6),
Text(p['name'] as String, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
Text(nick, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 11)),
const SizedBox(height: 4),
Text(
p['bio'] as String,
maxLines: 2,
textAlign: TextAlign.center,
overflow: TextOverflow.ellipsis,
style: const TextStyle(color: Colors.white60, fontSize: 10.5),
),
const Spacer(),
// Кнопка Подписаться
SizedBox(
width: double.infinity,
height: 30,
child: OutlinedButton(
style: OutlinedButton.styleFrom(
padding: EdgeInsets.zero,
side: BorderSide(color: isSub ? Colors.white24 : const Color(0xFF00F0FF)),
foregroundColor: isSub ? Colors.white60 : const Color(0xFF00F0FF),
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
),
onPressed: () {
setState(() {
if (isSub) {
_followed.remove(nick);
} else {
_followed.add(nick);
}
});
},
child: Text(isSub ? 'Вы подписаны' : '+ Подписаться', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
),
),
const SizedBox(height: 5),
// Кнопка В Гарем (500 NEON)
SizedBox(
width: double.infinity,
height: 31,
child: ElevatedButton(
style: ElevatedButton.styleFrom(
padding: EdgeInsets.zero,
backgroundColor: inHarem ? Colors.white12 : const Color(0xFFFF2466),
foregroundColor: inHarem ? Colors.white54 : Colors.white,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
),
onPressed: inHarem ? null : () => _buyToHarem(p),
child: Text(
inHarem ? 'В вашем Гареме ❤️' : 'В Гарем • 500 ⚡',
style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
),
),
),
],
),
);
},
),
),
],
),
),
);
}
}
