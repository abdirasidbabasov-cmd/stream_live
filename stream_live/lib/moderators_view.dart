import 'package:flutter/material.dart';

class ModeratorsView extends StatefulWidget {
  final VoidCallback onBack;
  const ModeratorsView({super.key, required this.onBack});

  @override
  State<ModeratorsView> createState() => _ModeratorsViewState();
}

class _ModeratorsViewState extends State<ModeratorsView> {
  final List<Map<String, dynamic>> _assigned = [];
  final List<Map<String, dynamic>> _recommended = [
    {'name': 'Болексын', 'sub': 'Болексын', 'color': const Color(0xFF1B5E20)},
    {'name': 'Makosya 🐱', 'sub': 'Makosya 🐱', 'color': const Color(0xFF455A64)},
    {'name': 'Igamberdiev_17', 'sub': 'Igamberdiev_17', 'color': const Color(0xFF3E2723)},
    {'name': '@alina_kz', 'sub': 'alina_kz', 'color': const Color(0xFF880E4F)},
  ];

  void _addCustom() {
    final c = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Назначить модератора', style: TextStyle(fontSize: 16)),
        content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(hintText: 'Введите @username...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55)),
            onPressed: () {
              final txt = c.text.trim();
              if (txt.isNotEmpty) {
                setState(() => _assigned.add({'name': txt, 'sub': txt, 'color': const Color(0xFF1565C0)}));
              }
              Navigator.pop(ctx);
            },
            child: const Text('Добавить', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _userTile(Map<String, dynamic> u, {required bool isAdded}) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(
      radius: 22,
      backgroundColor: u['color'] as Color,
      child: Text((u['name'] as String).toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
    ),
    title: Text(u['name'], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
    subtitle: Text(u['sub'], style: const TextStyle(fontSize: 12, color: Colors.grey)),
    trailing: SizedBox(
      height: 30,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isAdded ? const Color(0xFFF1F1F2) : const Color(0xFFFE2C55),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        onPressed: () {
          setState(() {
            if (isAdded) {
              _assigned.remove(u);
              _recommended.add(u);
            } else {
              _recommended.remove(u);
              _assigned.add(u);
            }
          });
        },
        child: Text(isAdded ? 'Удалить' : 'Добавить', style: TextStyle(color: isAdded ? Colors.black87 : Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 12, 16, 4),
        child: Row(children: [
          IconButton(icon: const Icon(Icons.arrow_back_ios, size: 18), onPressed: widget.onBack),
          const Spacer(),
          Text('Управление модераторами(${_assigned.length}/30)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const Spacer(),
          const Icon(Icons.help_outline, size: 22, color: Colors.black87),
        ]),
      ),
      Expanded(
        child: ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [
          if (_assigned.isEmpty) ...[
            const SizedBox(height: 16),
            const Icon(Icons.shield_outlined, size: 42, color: Colors.black26),
            const SizedBox(height: 8),
            const Text('Пока нет модераторов трансляции', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text(
              'Назначьте модераторов, которые будут помогать управлять настройками комментариев, заглушенными или заблокированными аккаунтами и другими функциями.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.35),
            ),
            const SizedBox(height: 20),
          ] else ...[
            const Padding(padding: EdgeInsets.only(top: 8, bottom: 4), child: Text('Назначенные модераторы', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600))),
            ..._assigned.map((u) => _userTile(u, isAdded: true)),
            const Divider(),
          ],
          if (_recommended.isNotEmpty) ...[
            const Padding(padding: EdgeInsets.only(top: 8, bottom: 4), child: Text('Рекомендуемые модераторы', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600))),
            ..._recommended.map((u) => _userTile(u, isAdded: false)),
          ],
        ]),
      ),
      Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        color: Colors.white,
        child: Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(backgroundColor: const Color(0xFFF5F5F7), side: BorderSide.none, padding: const EdgeInsets.symmetric(vertical: 12)),
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('История действий: активных модераторов ${_assigned.length}'))),
              icon: const Icon(Icons.history, color: Colors.black87, size: 20),
              label: const Text('История', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(backgroundColor: const Color(0xFFF5F5F7), side: BorderSide.none, padding: const EdgeInsets.symmetric(vertical: 12)),
              onPressed: _addCustom,
              icon: const Icon(Icons.person_add_outlined, color: Colors.black87, size: 20),
              label: const Text('Управление', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      ),
    ]);
  }
}
