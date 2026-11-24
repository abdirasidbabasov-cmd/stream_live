import 'package:flutter/material.dart';

class ClanScreen extends StatefulWidget {
  const ClanScreen({super.key});
  @override
  State<ClanScreen> createState() => _ClanScreenState();
}

class _ClanScreenState extends State<ClanScreen> {
  int _tab = 0;
  String _clanTag = 'AB';

  final List<Map<String, dynamic>> _members = [
    {'name': 'Makosya 🐱', 'lvl': 'Ур. 8', 'days': '907 дней', 'top': true, 'color': const Color(0xFF455A64)},
    {'name': 'Болексын', 'lvl': 'Ур. 1', 'days': '593 дня', 'top': false, 'color': const Color(0xFF1B5E20)},
    {'name': 'NuR', 'lvl': 'Ур. 1', 'days': '548 дней', 'top': false, 'color': const Color(0xFF212121)},
    {'name': 'MAKE_013', 'lvl': 'Ур. 1', 'days': '582 дня', 'top': false, 'color': const Color(0xFF4E342E)},
  ];

  void _editTag() {
    final c = TextEditingController(text: _clanTag);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Значок клана (до 3 букв)', style: TextStyle(fontSize: 16)),
        content: TextField(controller: c, maxLength: 3, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55)),
            onPressed: () {
              if (c.text.trim().isNotEmpty) setState(() => _clanTag = c.text.trim().toUpperCase());
              Navigator.pop(ctx);
            },
            child: const Text('Сохранить', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _statCol(String n, String label) => Column(children: [
    Text(n, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
    const SizedBox(height: 4),
    Text(label, style: const TextStyle(fontSize: 11.5, color: Colors.grey)),
  ]);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F5F7),
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20), onPressed: () => Navigator.pop(context)),
        actions: const [
          CircleAvatar(radius: 14, backgroundColor: Color(0xFF5865F2), child: Icon(Icons.discord, color: Colors.white, size: 16)),
          SizedBox(width: 12),
          Icon(Icons.content_copy_outlined, color: Colors.black87, size: 22),
          SizedBox(width: 12),
          Icon(Icons.help_outline, color: Colors.black87, size: 23),
          SizedBox(width: 14),
        ],
      ),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text('Клан автора A.B', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: _editTag,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              const Text('😊', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Expanded(child: Text('Теперь можно настроить эмоции клана ($_clanTag)', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
              const Icon(Icons.chevron_right, color: Colors.grey, size: 18),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            _statCol('${_members.length}', 'Участники ⓘ'),
            _statCol('0', 'От всего сердца'),
            _statCol('0', 'Суперклан >'),
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF2196F3), Color(0xFF42A5F5)]),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Фантастическое путешествие', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
              SizedBox(height: 4),
              Text('Участвуйте в кампании клана...', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ])),
            Text('🦛', style: TextStyle(fontSize: 38)),
          ]),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: Container(
            decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
            child: Column(children: [
              Row(children: [
                Expanded(child: InkWell(
                  onTap: () => setState(() => _tab = 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _tab == 0 ? Colors.black : Colors.black12, width: _tab == 0 ? 2 : 0.5))),
                    child: Text('Все участники ▾', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: _tab == 0 ? Colors.black : Colors.grey)),
                  ),
                )),
                Expanded(child: InkWell(
                  onTap: () => setState(() => _tab = 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: _tab == 1 ? Colors.black : Colors.black12, width: _tab == 1 ? 2 : 0.5))),
                    child: Text('Инструменты клана', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: _tab == 1 ? Colors.black : Colors.grey)),
                  ),
                )),
              ]),
              Expanded(
                child: _tab == 0
                    ? ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: _members.length,
                        itemBuilder: (_, i) {
                          final m = _members[i];
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: CircleAvatar(radius: 22, backgroundColor: m['color'] as Color, child: Text((m['name'] as String).toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                            title: Row(children: [
                              Text(m['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(color: m['top'] == true ? const Color(0xFFFF8A65) : Colors.black12, borderRadius: BorderRadius.circular(6)),
                                child: Text(_clanTag, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: m['top'] == true ? Colors.white : Colors.black54)),
                              ),
                            ]),
                            subtitle: Text('${m['lvl']}  |  ${m['days']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                            trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                          );
                        },
                      )
                    : ListView(padding: const EdgeInsets.all(16), children: [
                        ListTile(leading: const Icon(Icons.badge_outlined), title: const Text('Значок клана'), trailing: Text('$_clanTag >'), onTap: _editTag),
                        const ListTile(leading: Icon(Icons.card_giftcard), title: Text('Бонусы и стикеры клана'), trailing: Icon(Icons.chevron_right)),
                      ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
