import 'package:flutter/material.dart';

class EffectsSheet extends StatefulWidget {
  final String? selectedId;
  final Function(String? id, String? name, Color? tint) onSelect;

  const EffectsSheet({super.key, required this.selectedId, required this.onSelect});

  @override
  State<EffectsSheet> createState() => _EffectsSheetState();
}

class _EffectsSheetState extends State<EffectsSheet> {
  int _cat = 0;
  final List<String> _cats = [
    'Популярное', 'Новое', 'Аксессуары', 'Макияж', 'Смешное', 'Фон пользователя', 'Образы', 'Вайб', 'Движение'
  ];

  final List<List<Map<String, dynamic>>> _items = [
    [
      {'id': 'lf26', 'name': 'LIVE FEST 26', 'icon': '👑', 'c': const Color(0xFF006064)},
      {'id': 'beard', 'name': 'Борода', 'icon': '🧔', 'c': const Color(0xFF4E342E)},
      {'id': 'green', 'name': 'Зелёный фон', 'icon': '🖼️', 'c': const Color(0xFF2E7D32)},
      {'id': 'glow', 'name': 'Сияние', 'icon': '✨', 'c': const Color(0xFF880E4F)},
      {'id': 'smile', 'name': 'Улыбка', 'icon': '😄', 'c': const Color(0xFFE65100)},
      {'id': 'cat', 'name': 'Котик', 'icon': '🐱', 'c': const Color(0xFFF57F17)},
      {'id': 'skull', 'name': 'Череп', 'icon': '💀', 'c': const Color(0xFF263238)},
      {'id': 'neon', 'name': 'Неон', 'icon': '🟣', 'c': const Color(0xFF4A148C)},
      {'id': 'ai_duo', 'name': 'AI Двойник', 'icon': '🤖', 'c': const Color(0xFF1565C0)},
      {'id': 'retro', 'name': 'Ретро', 'icon': '📼', 'c': const Color(0xFF3E2723)},
    ],
    [
      {'id': 'n1', 'name': 'Молнии', 'icon': '⚡', 'c': const Color(0xFF0D47A1)},
      {'id': 'n2', 'name': 'Мишка', 'icon': '🧸', 'c': const Color(0xFF6D4C41)},
      {'id': 'n3', 'name': 'Очки VIP', 'icon': '🕶️', 'c': const Color(0xFF212121)},
      {'id': 'n4', 'name': 'Мультяшка', 'icon': '👶', 'c': const Color(0xFFAD1457)},
      {'id': 'n5', 'name': 'Боксёр', 'icon': '🥊', 'c': const Color(0xFFB71C1C)},
    ],
    [
      {'id': 'a1', 'name': 'Очки', 'icon': '👓', 'c': const Color(0xFF37474F)},
      {'id': 'a2', 'name': 'Бабочки', 'icon': '🦋', 'c': const Color(0xFF0277BD)},
      {'id': 'a3', 'name': 'Нимб', 'icon': '😇', 'c': const Color(0xFFF9A825)},
      {'id': 'a4', 'name': 'Уточка', 'icon': '🐥', 'c': const Color(0xFFEF6C00)},
      {'id': 'a5', 'name': 'Шляпа', 'icon': '🤠', 'c': const Color(0xFF5D4037)},
    ],
    [
      {'id': 'm1', 'name': 'Веснушки', 'icon': '🌸', 'c': const Color(0xFF8D6E63)},
      {'id': 'm2', 'name': 'Бронза', 'icon': '☀️', 'c': const Color(0xFFBF360C)},
      {'id': 'm3', 'name': 'Румянец', 'icon': '🌺', 'c': const Color(0xFFC2185B)},
      {'id': 'm4', 'name': 'Стрелки', 'icon': '👁️', 'c': const Color(0xFF311B92)},
      {'id': 'm5', 'name': 'Гламур', 'icon': '💄', 'c': const Color(0xFF880E4F)},
    ],
    [
      {'id': 'f1', 'name': 'Пряник', 'icon': '🍪', 'c': const Color(0xFF6D4C41)},
      {'id': 'f2', 'name': 'Большой рот', 'icon': '👄', 'c': const Color(0xFFD84315)},
      {'id': 'f3', 'name': 'Банан', 'icon': '🍌', 'c': const Color(0xFFFBC02D)},
      {'id': 'f4', 'name': 'Кот мем', 'icon': '🙀', 'c': const Color(0xFF455A64)},
      {'id': 'f5', 'name': 'Чипсы', 'icon': '🍟', 'c': const Color(0xFFE65100)},
    ],
    [
      {'id': 'b1', 'name': 'AI Фон', 'icon': '🌌', 'c': const Color(0xFF4527A0)},
      {'id': 'b2', 'name': 'Космос', 'icon': '🚀', 'c': const Color(0xFF0D47A1)},
      {'id': 'b3', 'name': 'Салют', 'icon': '🎆', 'c': const Color(0xFFAD1457)},
      {'id': 'b4', 'name': 'Лес', 'icon': '🌲', 'c': const Color(0xFF1B5E20)},
      {'id': 'b5', 'name': 'Рамазан', 'icon': '🏮', 'c': const Color(0xFFE65100)},
    ],
    [
      {'id': 'o1', 'name': 'Лев', 'icon': '🦁', 'c': const Color(0xFFEF6C00)},
      {'id': 'o2', 'name': 'Енот', 'icon': '🦝', 'c': const Color(0xFF37474F)},
      {'id': 'o3', 'name': 'Апельсин', 'icon': '🍊', 'c': const Color(0xFFF57C00)},
      {'id': 'o4', 'name': 'Тигр', 'icon': '🐯', 'c': const Color(0xFFD84315)},
      {'id': 'o5', 'name': 'Ленивец', 'icon': '🦥', 'c': const Color(0xFF5D4037)},
    ],
  ];

  @override
  Widget build(BuildContext context) {
    final list = _items[_cat < _items.length ? _cat : _items.length - 1];
    return Container(
      height: MediaQuery.of(context).size.height * 0.48,
      decoration: const BoxDecoration(color: Color(0xE61C1C1E), borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      child: Column(children: [
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            children: [
              const Icon(Icons.search, color: Colors.white70, size: 22),
              const SizedBox(width: 12),
              const Icon(Icons.bookmark_border, color: Colors.white70, size: 22),
              const SizedBox(width: 14),
              ...List.generate(_cats.length, (i) => GestureDetector(
                onTap: () => setState(() => _cat = i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_cats[i], style: TextStyle(color: _cat == i ? Colors.white : Colors.white54, fontWeight: FontWeight.bold, fontSize: 13)),
                    if (_cat == i) Container(margin: const EdgeInsets.only(top: 3), height: 2, width: 28, color: Colors.white),
                  ]),
                ),
              )),
            ],
          ),
        ),
        const Divider(height: 1, color: Colors.white12),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: list.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 5, crossAxisSpacing: 8, mainAxisSpacing: 8),
            itemBuilder: (_, i) {
              final item = list[i];
              final active = widget.selectedId == item['id'];
              return GestureDetector(
                onTap: () => widget.onSelect(active ? null : item['id'], active ? null : item['name'], active ? null : item['c']),
                child: Container(
                  decoration: BoxDecoration(
                    color: item['c'] as Color,
                    borderRadius: BorderRadius.circular(12),
                    border: active ? Border.all(color: Colors.white, width: 2.5) : null,
                  ),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(item['icon'], style: const TextStyle(fontSize: 26)),
                    const SizedBox(height: 2),
                    Text(item['name'], style: const TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                  ]),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}
