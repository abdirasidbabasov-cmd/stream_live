import 'package:flutter/material.dart';

class HaremScreen extends StatefulWidget {
  final List<Map<String, dynamic>> harem;
  final VoidCallback onChanged;

  const HaremScreen({super.key, required this.harem, required this.onChanged});

  @override
  State<HaremScreen> createState() => _HaremScreenState();
}

class _HaremScreenState extends State<HaremScreen> {
  final _roles = ['Главная 👑', 'Фаворит 💎', 'VIP 🔥', 'Муза ✨'];

  @override
  void initState() {
    super.initState();
    if (widget.harem.length <= 1) {
      widget.harem.addAll([
        {'name': '@madina_almaty', 'role': 'Фаворит 💎', 'age': '21', 'city': 'Алматы'},
        {'name': '@aigerim_vip', 'role': 'Муза ✨', 'age': '23', 'city': 'Астана'},
      ]);
    }
  }

  void _addMemberDialog() {
    final nameCtrl = TextEditingController();
    final cityCtrl = TextEditingController(text: 'Алматы');
    String selectedRole = _roles.first;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          backgroundColor: const Color(0xFF141620),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFF00F0FF), width: 0.7)),
          title: const Text('Новая анкета в Гарем', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Никнейм (@username)',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: const Color(0xFF1C1F2E),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: cityCtrl,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Город',
                hintStyle: const TextStyle(color: Colors.white38),
                filled: true,
                fillColor: const Color(0xFF1C1F2E),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _roles.map((r) {
                final active = selectedRole == r;
                return GestureDetector(
                  onTap: () => setDlg(() => selectedRole = r),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFFFF2466) : const Color(0xFF1C1F2E),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(r, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600)),
                  ),
                );
              }).toList(),
            ),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена', style: TextStyle(color: Colors.white54))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F0FF), foregroundColor: Colors.black),
              onPressed: () {
                var nick = nameCtrl.text.trim();
                if (nick.isNotEmpty) {
                  if (!nick.startsWith('@')) nick = '@$nick';
                  setState(() {
                    widget.harem.add({
                      'name': nick,
                      'role': selectedRole,
                      'age': '22',
                      'city': cityCtrl.text.trim().isEmpty ? 'Алматы' : cityCtrl.text.trim(),
                    });
                  });
                  widget.onChanged();
                }
                Navigator.pop(ctx);
              },
              child: const Text('Добавить', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  void _openProfileCard(Map<String, dynamic> member) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141620),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('${member['name']} • ${member['city'] ?? 'Алматы'}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
            const SizedBox(height: 4),
            Text('Текущий статус: ${member['role']}', style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 13)),
            const SizedBox(height: 14),
            ..._roles.map((r) => ListTile(
              dense: true,
              title: Text(r, style: const TextStyle(color: Colors.white)),
              trailing: member['role'] == r ? const Icon(Icons.check_circle, color: Color(0xFF00F0FF)) : null,
              onTap: () {
                setState(() => member['role'] = r);
                widget.onChanged();
                Navigator.pop(ctx);
              },
            )),
            ListTile(
              dense: true,
              leading: const Icon(Icons.delete_outline, color: Color(0xFFFF2466)),
              title: const Text('Удалить анкету из Гарема', style: TextStyle(color: Color(0xFFFF2466), fontWeight: FontWeight.bold)),
              onTap: () {
                setState(() => widget.harem.remove(member));
                widget.onChanged();
                Navigator.pop(ctx);
              },
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gradients = [
      [const Color(0xFF2B103A), const Color(0xFF12141E)],
      [const Color(0xFF0D2B38), const Color(0xFF12141E)],
      [const Color(0xFF2E1A12), const Color(0xFF12141E)],
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),
      appBar: AppBar(
        backgroundColor: const Color(0xFF12141D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(children: [
          const Text('Гарем', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: const Color(0xFFFF2466), borderRadius: BorderRadius.circular(10)),
            child: Text('${widget.harem.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _addMemberDialog,
              icon: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF00F0FF), size: 19),
              label: const Text('+ Анкета', style: TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: widget.harem.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.68,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        itemBuilder: (_, i) {
          final m = widget.harem[i];
          final name = (m['name'] ?? '@user').toString();
          final initials = name.replaceAll('@', '').padRight(2, 'U').substring(0, 2).toUpperCase();
          final isTop = i == 0;
          final borderCol = isTop ? const Color(0xFFFF2466) : const Color(0xFF00F0FF);
          final grad = gradients[i % gradients.length];

          return GestureDetector(
            onTap: () => _openProfileCard(m),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: grad),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderCol.withOpacity(0.55), width: 1.2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(color: Color(0xFF00E676), shape: BoxShape.circle),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)]),
                    ),
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: const Color(0xFF0E1017),

child: Text(initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
),
),
Column(children: [
Text(
name,
maxLines: 1,
overflow: TextOverflow.ellipsis,
style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11.5),
),
const SizedBox(height: 2),
Text(
'${m['city'] ?? 'Алматы'}, ${m['age'] ?? '22'}',
maxLines: 1,
overflow: TextOverflow.ellipsis,
style: const TextStyle(color: Colors.white54, fontSize: 10),
),
]),
Container(
padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
decoration: BoxDecoration(
color: isTop ? const Color(0xFFFF2466).withOpacity(0.25) : const Color(0xFF00F0FF).withOpacity(0.18),
borderRadius: BorderRadius.circular(8),
),
child: Text(
(m['role'] ?? 'VIP 🔥').toString(),
maxLines: 1,
overflow: TextOverflow.ellipsis,
style: TextStyle(color: isTop ? const Color(0xFFFF5277) : const Color(0xFF00F0FF), fontSize: 9.5, fontWeight: FontWeight.bold),
),
),
],
),
),
);
},
),
);
}
}
