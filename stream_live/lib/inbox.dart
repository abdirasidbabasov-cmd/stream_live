import 'package:flutter/material.dart';

class InboxTab extends StatefulWidget {
  const InboxTab({super.key});
  @override
  State<InboxTab> createState() => _InboxTabState();
}

class _InboxTabState extends State<InboxTab> {
  final List<Map<String, dynamic>> _dialogs = [
    {'name': 'Болексын', 'msg': 'поделился(-ась) видео • 1 дн', 'color': const Color(0xFF1B5E20), 'wave': false},
    {'name': 'Makosya 🐱', 'msg': 'поделился(-ась) видео • 2 дн', 'color': const Color(0xFF455A64), 'wave': false},
    {'name': 'JB SERVIS', 'msg': 'Поздоровайтесь с JB SERVIS', 'color': const Color(0xFFE65100), 'wave': true},
    {'name': '😈', 'msg': 'поделился(-ась) фотогр... • 11 нояб', 'color': const Color(0xFF311B92), 'wave': false},
  ];

  void _reply(Map<String, dynamic> d) {
    final c = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Чат: ${d['name']}'),
        content: TextField(controller: c, autofocus: true, decoration: const InputDecoration(hintText: 'Сообщение...')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          ElevatedButton(
            onPressed: () {
              if (c.text.isNotEmpty) setState(() { d['msg'] = 'Вы: ${c.text}'; d['wave'] = false; });
              Navigator.pop(ctx);
            },
            child: const Text('Отправить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stories = [
      {'name': 'shaxhnoza', 'c': const Color(0xFF263238)},
      {'name': 'Болексын', 'c': const Color(0xFF1B5E20)},
      {'name': 'mebel', 'c': const Color(0xFF880E4F)},
    ];
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white, elevation: 0, centerTitle: true,
        leading: const Icon(Icons.group_add_outlined, color: Colors.black),
        title: const Row(mainAxisSize: MainAxisSize.min, children: [
          Text('Входящие', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 17)),
          SizedBox(width: 5),
          CircleAvatar(radius: 4, backgroundColor: Colors.green),
        ]),
        actions: const [Padding(padding: EdgeInsets.only(right: 12), child: Icon(Icons.search, color: Colors.black))],
      ),
      body: ListView(children: [
        SizedBox(
          height: 110,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
            Padding(padding: const EdgeInsets.only(right: 12), child: Column(children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: const Color(0xFFF1F1F2), borderRadius: BorderRadius.circular(10)), child: const Text('Поболтаем', style: TextStyle(fontSize: 10))),
              const SizedBox(height: 3),
              const CircleAvatar(radius: 26, backgroundColor: Color(0xFF111111), child: Text('AB', style: TextStyle(color: Color(0xFFD4AF37), fontWeight: FontWeight.bold))),
              const SizedBox(height: 4),
              const Text('Создать', style: TextStyle(fontSize: 11)),
            ])),
            ...stories.map((s) => Padding(padding: const EdgeInsets.only(right: 12, top: 18), child: Column(children: [
              Container(padding: const EdgeInsets.all(2), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF20D5EC), width: 2)), child: CircleAvatar(radius: 24, backgroundColor: s['c'] as Color, child: Text((s['name'] as String).toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)))),
              const SizedBox(height: 4),
              Text(s['name'] as String, style: const TextStyle(fontSize: 11)),
            ]))),
          ]),
        ),
        const ListTile(leading: CircleAvatar(radius: 23, backgroundColor: Color(0xFF20B8F5), child: Icon(Icons.people, color: Colors.white)), title: Text('Раздел «Новые подписчики»', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)), subtitle: Text('Ищите их в разделе «Активность»', style: TextStyle(fontSize: 12, color: Colors.grey))),
        const ListTile(leading: CircleAvatar(radius: 23, backgroundColor: Color(0xFFFF2E63), child: Icon(Icons.bolt, color: Colors.white)), title: Text('Активность и новые подписч...', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)), subtitle: Text('Наргиз понравилось ваше видео.', style: TextStyle(fontSize: 12, color: Colors.grey))),
        const ListTile(leading: CircleAvatar(radius: 23, backgroundColor: Color(0xFF1A233A), child: Icon(Icons.inbox, color: Colors.white)), title: Text('Уведомления системы', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)), subtitle: Text('СТРИМ: Попробуйте игр... • 12 ч', style: TextStyle(fontSize: 12, color: Colors.grey)), trailing: CircleAvatar(radius: 4, backgroundColor: Color(0xFFFE2C55))),
        ..._dialogs.map((d) => ListTile(
          onTap: () => _reply(d),
          leading: CircleAvatar(radius: 23, backgroundColor: d['color'] as Color, child: Text((d['name'] as String), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
          title: Text(d['name'] as String, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          subtitle: Text(d['msg'] as String, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          trailing: d['wave'] == true ? const CircleAvatar(radius: 15, backgroundColor: Color(0xFFF1F1F2), child: Text('👋', style: TextStyle(fontSize: 14))) : const Icon(Icons.camera_alt_outlined, color: Colors.grey, size: 22),
        )),
      ]),
    );
  }
}
