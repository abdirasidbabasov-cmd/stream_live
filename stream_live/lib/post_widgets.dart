import 'package:flutter/material.dart';

void openCommentsSheet(BuildContext context, Map<String, dynamic> post, VoidCallback onUpdate) {
  final List<Map<String, dynamic>> list = (post['commentList'] as List<Map<String, dynamic>>?) ??
      [
        {'user': '@alina_kz', 'text': 'Огонь 🔥🔥🔥', 'likes': 4, 'liked': false},
        {'user': 'Болексын', 'text': 'Красава брат 🤝', 'likes': 2, 'liked': true},
      ];
  post['commentList'] = list;
  final ctrl = TextEditingController();

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModal) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.58,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('${list.length} комментариев', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final c = list[i];
                  return ListTile(
                    dense: true,
                    leading: CircleAvatar(radius: 16, backgroundColor: const Color(0xFF263238), child: Text((c['user'] as String)[1].toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 12))),
                    title: Text(c['user'], style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
                    subtitle: Text(c['text'], style: const TextStyle(fontSize: 13.5, color: Colors.black87)),
                    trailing: GestureDetector(
                      onTap: () => setModal(() { c['liked'] = !c['liked']; c['likes'] += c['liked'] ? 1 : -1; }),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(c['liked'] ? Icons.favorite : Icons.favorite_border, size: 17, color: c['liked'] ? const Color(0xFFFE2C55) : Colors.grey),
                        Text('${c['likes']}', style: const TextStyle(fontSize: 10, color: Colors.grey)),
                      ]),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 6, 8, 12),
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: Colors.black12))),
              child: Row(children: [
                const CircleAvatar(radius: 15, backgroundColor: Color(0xFF111111), child: Text('AB', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 10, fontWeight: FontWeight.bold))),
                const SizedBox(width: 8),
                Expanded(child: TextField(controller: ctrl, decoration: const InputDecoration(hintText: 'Добавьте комментарий...', border: InputBorder.none, isDense: true))),
                IconButton(
                  icon: const Icon(Icons.send, color: Color(0xFFFE2C55)),
                  onPressed: () {
                    if (ctrl.text.trim().isNotEmpty) {
                      setModal(() => list.add({'user': '@a.babashov', 'text': ctrl.text.trim(), 'likes': 0, 'liked': false}));
                      ctrl.clear();
                      onUpdate();
                    }
                  },
                ),
              ]),
            ),
          ]),
        ),
      ),
    ),
  );
}

class FullScreenPostView extends StatefulWidget {
  final Map<String, dynamic> post;
  final VoidCallback onDelete;
  final VoidCallback onPinToggle;
  const FullScreenPostView({super.key, required this.post, required this.onDelete, required this.onPinToggle});

  @override
  State<FullScreenPostView> createState() => _FullScreenPostViewState();
}

class _FullScreenPostViewState extends State<FullScreenPostView> {
  bool _liked = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.post;
    final commentsCount = ((p['commentList'] as List?)?.length ?? 2).toString();
    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [p['color'] as Color, Colors.black])),
        padding: const EdgeInsets.fromLTRB(16, 44, 12, 24),
        child: Column(children: [
          Row(children: [
            IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white), onPressed: () => Navigator.pop(context)),
            const Spacer(),
            IconButton(icon: Icon(p['pin'] == true ? Icons.push_pin : Icons.push_pin_outlined, color: Colors.amber), onPressed: () { widget.onPinToggle(); setState(() {}); }),
            IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () { widget.onDelete(); Navigator.pop(context); }),
          ]),
          const Spacer(),
          Text(p['desc'], textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const Spacer(),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p['author'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 4),
              Text('${p['views']} просмотров', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ])),
            Column(children: [
              IconButton(icon: Icon(Icons.favorite, color: _liked ? const Color(0xFFFE2C55) : Colors.white, size: 32), onPressed: () => setState(() => _liked = !_liked)),
              Text(_liked ? '1' : '0', style: const TextStyle(color: Colors.white, fontSize: 11)),
              const SizedBox(height: 10),
              IconButton(icon: const Icon(Icons.chat_bubble, color: Colors.white, size: 30), onPressed: () => openCommentsSheet(context, p, () => setState(() {}))),
              Text(commentsCount, style: const TextStyle(color: Colors.white, fontSize: 11)),
            ]),
          ]),
        ]),
      ),
    );
  }
}
