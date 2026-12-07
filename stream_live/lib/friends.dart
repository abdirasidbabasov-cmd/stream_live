import 'package:flutter/material.dart';

class FriendsTab extends StatefulWidget {
  final int bal;
  final List<Map<String, dynamic>> users;
  final Function(int) onBuy;

  const FriendsTab({super.key, required this.bal, required this.users, required this.onBuy});

  @override
  State<FriendsTab> createState() => _FriendsTabState();
}

class _FriendsTabState extends State<FriendsTab> {
  final List<Map<String, dynamic>> _feed = [
    {
      'author': 'Болексын',
      'time': '2 д. назад',
      'title': 'В этот день',
      'sub': '19 нояб 2025',
      'tag': '#ВэтотДень',
      'note': 'Содержит контент, созданный ИИ',
      'likes': 12,
      'liked': false,
      'comments': 2,
      'shares': 1,
      'color': const Color(0xFF1B4332),
    },
    {
      'author': '@alina_kz',
      'time': '5 ч. назад',
      'title': 'Вечерний Алматы 🏔️',
      'sub': 'Кок-Тобе на закате',
      'tag': '#Алматы #Друзья',
      'note': 'Оригинальный звук — alina_kz',
      'likes': 84,
      'liked': true,
      'comments': 9,
      'shares': 4,
      'color': const Color(0xFF3C096C),
    },
  ];

  void _openMarket() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF161616),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            Text('Витрина друзей • Баланс: ${widget.bal} ⚡ NEON', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            Expanded(
              child: GridView.builder(
                itemCount: widget.users.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 0.72, crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemBuilder: (_, i) {
                  final u = widget.users[i];
                  return Container(
                    decoration: BoxDecoration(color: u['color'], borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.all(6),
                    child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                      const Icon(Icons.person, color: Colors.white70, size: 32),
                      const Spacer(),
                      Text(u['name'], style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 22, width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: u['bought'] ? Colors.green : Colors.pinkAccent, padding: EdgeInsets.zero),
                          onPressed: () { widget.onBuy(i); setModal(() {}); },
                          child: Text(u['bought'] ? 'В гареме' : '${u['price']} ⚡ NEON', style: const TextStyle(fontSize: 9, color: Colors.white)),
                        ),
                      ),
                    ]),
                  );
                },
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _actionBtn(IconData ic, String label, {Color color = Colors.white, VoidCallback? onTap}) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(children: [
        Icon(ic, color: color, size: 30, shadows: const [Shadow(color: Colors.black54, blurRadius: 6)]),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
      ]),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: _feed.length,
          itemBuilder: (_, i) {
            final p = _feed[i];
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [p['color'], Colors.black]),
              ),
              padding: const EdgeInsets.fromLTRB(16, 100, 12, 16),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Center(
                      child: Column(children: [
                        Text(p['title'], style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, shadows: [Shadow(color: Colors.black87, blurRadius: 10)])),
                        Text(p['sub'], style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                    const SizedBox(height: 110),
                    Text('${p['author']} • ${p['time']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(p['tag'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 4),
                    Text(p['note'], style: const TextStyle(color: Colors.white60, fontSize: 11)),
                  ]),
                ),
                Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  Stack(clipBehavior: Clip.none, children: [
                    const CircleAvatar(radius: 22, backgroundColor: Colors.white, child: CircleAvatar(radius: 20, backgroundColor: Color(0xFF111111), child: Text('АЛ', style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold)))),
                    Positioned(bottom: -6, left: 13, child: Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(color: Color(0xFFFE2C55), shape: BoxShape.circle), child: const Icon(Icons.add, size: 12, color: Colors.white))),
                  ]),
                  const SizedBox(height: 14),
                  _actionBtn(Icons.favorite, '${p['likes']}', color: p['liked'] ? const Color(0xFFFE2C55) : Colors.white, onTap: () => setState(() { p['liked'] = !p['liked']; p['likes'] += p['liked'] ? 1 : -1; })),
                  _actionBtn(Icons.chat_bubble, '${p['comments']}'),
                  _actionBtn(Icons.bookmark, '2'),
                  _actionBtn(Icons.reply, '${p['shares']}'),
                ]),
              ]),
            );
          },
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(children: [
              const CircleAvatar(radius: 16, backgroundColor: Color(0xFF111111), child: Text('AB', style: TextStyle(color: Colors.amber, fontSize: 10))),
              const SizedBox(width: 6),
              Container(padding: const EdgeInsets.all(1.5), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF20D5EC), width: 1.5)), child: const CircleAvatar(radius: 15, backgroundColor: Color(0xFF1B5E20), child: Text('Б', style: TextStyle(color: Colors.white, fontSize: 11)))),
              const Spacer(),
              const Text('Друзья', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
              const Spacer(),
              IconButton(icon: const Icon(Icons.search, color: Colors.white, size: 26), onPressed: _openMarket),
            ]),
          ),
        ),
      ]),
    );
  }
}