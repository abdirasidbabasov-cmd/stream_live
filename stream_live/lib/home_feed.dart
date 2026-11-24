import 'package:flutter/material.dart';

class HomeFeedScreen extends StatefulWidget {
  final List<Map<String, dynamic>> posts;
  final VoidCallback onOpenLive, onOpenSearch;
  final Function(int, String) onGift;
  const HomeFeedScreen({super.key, required this.posts, required this.onOpenLive, required this.onOpenSearch, required this.onGift});
  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen> {
  int _topTab = 1;

  void _openComments(Map<String, dynamic> post) {
    final ctrl = TextEditingController();
    final List<String> list = List<String>.from(post['commentsList'] ?? ['@arman: Круто! 🔥', '@alina_kz: Супер 👍']);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1C1C1C),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setM) => SafeArea(child: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, MediaQuery.of(ctx).viewInsets.bottom + 16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Комментарии (${list.length})', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          SizedBox(height: 150, child: ListView.builder(itemCount: list.length, itemBuilder: (_, i) => Text(list[i], style: const TextStyle(color: Colors.white)))),
          Row(children: [
            Expanded(child: TextField(controller: ctrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Комментарий...', hintStyle: TextStyle(color: Colors.white54)))),
            IconButton(icon: const Icon(Icons.send, color: Colors.pinkAccent), onPressed: () {
              if (ctrl.text.trim().isNotEmpty) { setM(() => list.add('@вы: ${ctrl.text.trim()}')); setState(() { post['commentsList'] = list; post['comments'] = list.length; }); ctrl.clear(); }
            }),
          ]),
        ]),
      ))),
    );
  }

  Widget _btn(IconData icon, String txt, Color c, VoidCallback tap) => GestureDetector(
    onTap: tap,
    child: Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Column(children: [Icon(icon, color: c, size: 30), Text(txt, style: const TextStyle(color: Colors.white, fontSize: 11))])),
  );

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      PageView.builder(
        scrollDirection: Axis.vertical,
        itemCount: widget.posts.length,
        itemBuilder: (_, i) {
          final p = widget.posts[i];
          final liked = p['isLiked'] ?? false;
          final saved = p['isSaved'] ?? false;
          return Container(
            color: p['color'] as Color,
            child: Stack(children: [
              const Center(child: Icon(Icons.play_arrow_rounded, size: 90, color: Colors.white24)),
              Positioned(right: 10, bottom: 16, child: Column(children: [
                CircleAvatar(radius: 20, backgroundColor: Colors.white, child: Text('${p['author']}'.replaceAll('@', '').toUpperCase(), style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
                const SizedBox(height: 10),
                _btn(Icons.favorite, '${p['likes'] ?? 264}', liked ? Colors.redAccent : Colors.white, () => setState(() { p['isLiked'] = !liked; p['likes'] = (p['likes'] ?? 264) + (!liked ? 1 : -1); })),
                _btn(Icons.chat_bubble, '${p['comments'] ?? 79}', Colors.white, () => _openComments(p)),
                _btn(Icons.bookmark, '${p['saves'] ?? 186}', saved ? Colors.amber : Colors.white, () => setState(() { p['isSaved'] = !saved; p['saves'] = (p['saves'] ?? 186) + (!saved ? 1 : -1); })),
                _btn(Icons.card_giftcard, 'Подарок', Colors.amber, () => widget.onGift(500, 'Подарок для ${p['author']}')),
                const SizedBox(height: 6),
                const CircleAvatar(radius: 16, backgroundColor: Colors.black87, child: Icon(Icons.music_note, color: Colors.white, size: 16)),
              ])),
              Positioned(left: 14, right: 72, bottom: 16, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${p['author']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text('${p['desc']}', style: const TextStyle(color: Colors.white, fontSize: 13)),
                const SizedBox(height: 6),
                Text('🎵 Оригинальный звук - ${p['author']}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ])),
            ]),
          );
        },
      ),
      SafeArea(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), child: Row(children: [
        GestureDetector(onTap: widget.onOpenLive, child: Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(6)), child: const Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)))),
        const Spacer(),
        GestureDetector(onTap: () => setState(() => _topTab = 0), child: Text('Подписки', style: TextStyle(color: _topTab == 0 ? Colors.white : Colors.white60, fontWeight: FontWeight.bold, fontSize: 16))),
        const SizedBox(width: 16),
        GestureDetector(onTap: () => setState(() => _topTab = 1), child: Text('Рекомендации', style: TextStyle(color: _topTab == 1 ? Colors.white : Colors.white60, fontWeight: FontWeight.bold, fontSize: 16))),
        const Spacer(),
        GestureDetector(onTap: widget.onOpenSearch, child: const Icon(Icons.search, color: Colors.white, size: 26)),
      ]))),
    ]);
  }
}
