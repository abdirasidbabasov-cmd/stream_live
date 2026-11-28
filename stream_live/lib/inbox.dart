import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'sl_logo.dart';

class InboxTab extends StatefulWidget {
  const InboxTab({super.key});

  @override
  State<InboxTab> createState() => _InboxTabState();
}

class _InboxTabState extends State<InboxTab> {
  final _searchCtrl = TextEditingController();
  bool _searching = false;

  final List<Map<String, dynamic>> _stories = [
    {'name': 'shaxhnoza', 'note': 'В эфире в 21:00 🔥', 'c': const Color(0xFF00796B)},
    {'name': 'Болексын', 'note': 'Новое видео!', 'c': const Color(0xFF2E7D32)},
    {'name': 'mebel', 'note': 'Скидки Алматы', 'c': const Color(0xFF880E4F)},
    {'name': 'Makosya', 'note': 'Скучаю 🐱', 'c': const Color(0xFF1565C0)},
  ];

  final List<Map<String, dynamic>> _chats = [
    {
      'name': 'Болексын',
      'msg': 'поделился(-ась) видео • 1 дн',
      'c': const Color(0xFF2E7D32),
      'unread': true,
      'history': ['Салам! Как эфир прошёл?', 'Огонь 🔥 народу много было!'],
    },
    {
      'name': 'Makosya 🐱',
      'msg': 'поделился(-ась) видео • 2 дн',
      'c': const Color(0xFF1565C0),
      'unread': false,
      'history': ['Привет! Когда следующий стрим?'],
    },
    {
      'name': 'JB SERVIS',
      'msg': 'Поздоровайтесь с JB SERVIS 👋',
      'c': const Color(0xFFD84315),
      'unread': false,
      'history': ['Здравствуйте! Подписались на ваш канал.'],
    },
    {
      'name': '😈 Night_KZ',
      'msg': 'поделился(-ась) фото • 11 нояб',
      'c': const Color(0xFF4A148C),
      'unread': false,
      'history': ['Топовый контент в Stream Live!'],
    },
  ];

  void _openChat(Map<String, dynamic> chat) {
    setState(() => chat['unread'] = false);
    final ctrl = TextEditingController();
    final msgs = List<String>.from(chat['history'] as List);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF12141D),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SizedBox(
            height: 440,
            child: Column(children: [
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white12))),
                child: Row(children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: chat['c'] as Color,
                    child: Text((chat['name'] as String)[0].toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(chat['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                      const Text('В сети • Stream Live', style: TextStyle(color: Color(0xFF00F0FF), fontSize: 11)),
                    ]),
                  ),
                  IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(ctx)),
                ]),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(14),
                  itemCount: msgs.length,
                  itemBuilder: (_, i) {
                    final isMe = msgs[i].startsWith('Вы: ');
                    final text = isMe ? msgs[i].substring(4) : msgs[i];
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          gradient: isMe ? const LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFF00838F)]) : null,
                          color: isMe ? null : const Color(0xFF1C1F2B),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(text, style: TextStyle(color: isMe ? Colors.black : Colors.white, fontWeight: isMe ? FontWeight.w600 : FontWeight.normal, fontSize: 13.5)),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 14),
                child: Row(children: [
                  Expanded(
                    child: TextField(
                      controller: ctrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13.5),
                      decoration: InputDecoration(
                        hintText: 'Написать сообщение...',
                        hintStyle: const TextStyle(color: Colors.white38),
                        filled: true,
                        fillColor: const Color(0xFF1A1D29),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      if (ctrl.text.trim().isNotEmpty) {
                        final t = ctrl.text.trim();
                        setModal(() => msgs.add('Вы: $t'));
                        setState(() {
                          (chat['history'] as List).add('Вы: $t');
                          chat['msg'] = 'Вы: $t • только что';
                        });
                        ctrl.clear();
                      }
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)]),
                      ),
                      child: const Icon(Icons.send_rounded, color: Colors.white, size: 19),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _systemCard(IconData icon, Color accent, String title, String sub, {bool dot = false}) => Container(
    margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xFF141620),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: accent.withOpacity(0.3)),
    ),
    child: Row(children: [
      Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(color: accent.withOpacity(0.18), shape: BoxShape.circle),
        child: Icon(icon, color: accent, size: 22),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5)),
          const SizedBox(height: 2),
          Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ]),
      ),
      if (dot)
        Container(
          width: 9,
          height: 9,
          decoration: const BoxDecoration(color: Color(0xFFFF2466), shape: BoxShape.circle),
        ),
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = q.isEmpty ? _chats : _chats.where((c) => (c['name'] as String).toLowerCase().contains(q)).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),
      body: SafeArea(
        child: Column(children: [
          // Неоновая верхняя панель Чаты
          Container(
            margin: const EdgeInsets.fromLTRB(10, 6, 10, 10),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF12141D),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.35)),
            ),
            child: Row(children: [
              const IconButton(icon: Icon(Icons.person_add_alt_1_outlined, color: Colors.white, size: 21), onPressed: null),
              const Spacer(),
              if (_searching)
                Expanded(
                  flex: 4,
                  child: TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: const InputDecoration(hintText: 'Поиск чатов...', hintStyle: TextStyle(color: Colors.white38), border: InputBorder.none),
                  ),
                )
              else
                Row(children: [
                  const Text('Чаты', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
                  const SizedBox(width: 6),
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF00F0FF), shape: BoxShape.circle)),
                ]),
              const Spacer(),
              IconButton(
icon: Icon(_searching ? Icons.close : Icons.search_rounded, color: Colors.white, size: 22),
onPressed: () => setState(() {
_searching = !_searching;
if (!_searching) _searchCtrl.clear();
}),
),
]),
),
// Лента историй и заметок сверху
SizedBox(
height: 98,
child: ListView(
scrollDirection: Axis.horizontal,
padding: const EdgeInsets.symmetric(horizontal: 12),
children: [
Padding(
padding: const EdgeInsets.only(right: 12),
child: Column(children: [
Stack(clipBehavior: Clip.none, children: [
const SlNeonLogo(size: 58),
Positioned(
bottom: -2,
right: -2,
child: Container(
padding: const EdgeInsets.all(2),
decoration: const BoxDecoration(color: Color(0xFF00F0FF), shape: BoxShape.circle),
child: const Icon(Icons.add, size: 13, color: Colors.black),
),
),
]),
const SizedBox(height: 6),
Text(UserSession.displayName, style: const TextStyle(color: Colors.white70, fontSize: 11)),
]),
),
..._stories.map((s) => Padding(
padding: const EdgeInsets.only(right: 12),
child: Column(children: [
Container(
padding: const EdgeInsets.all(2.5),
decoration: const BoxDecoration(
shape: BoxShape.circle,
gradient: LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)]),
),
child: CircleAvatar(
radius: 26,
backgroundColor: s['c'] as Color,
child: Text((s['name'] as String).substring(0, 2).toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
),
),
const SizedBox(height: 6),
Text(s['name'], style: const TextStyle(color: Colors.white70, fontSize: 11)),
]),
)),
],
),
),
Expanded(
child: ListView(
padding: const EdgeInsets.only(bottom: 95),
children: [
_systemCard(Icons.group_add_rounded, const Color(0xFF00F0FF), 'Новые подписчики', '3 человека подписались сегодня'),
_systemCard(Icons.bolt_rounded, const Color(0xFFFF2466), 'Активность и подарки', 'Наргиз понравилось ваше видео ❤️'),
_systemCard(Icons.notifications_active_rounded, const Color(0xFFAB47BC), 'Уведомления Stream Live', 'СТРИМ: Попробуйте новый PK-режим • 12 ч', dot: true),
const Padding(
padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
child: Text('Личные сообщения', style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold)),
),
...filtered.map((c) => GestureDetector(
onTap: () => _openChat(c),
child: Container(
margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
decoration: BoxDecoration(
color: const Color(0xFF141620),
borderRadius: BorderRadius.circular(16),
border: Border.all(color: c['unread'] == true ? const Color(0xFF00F0FF).withOpacity(0.5) : Colors.white10),
),
child: Row(children: [
CircleAvatar(
radius: 23,
backgroundColor: c['c'] as Color,
child: Text((c['name'] as String).substring(0, 2).toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
),
const SizedBox(width: 12),
Expanded(
child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Text(c['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
const SizedBox(height: 3),
Text(c['msg'], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: c['unread'] == true ? const Color(0xFF00F0FF) : Colors.white54, fontSize: 12)),
]),
),
Icon(Icons.photo_camera_outlined, color: c['unread'] == true ? const Color(0xFF00F0FF) : Colors.white38, size: 21),
]),
),
)),
],
),
),
]),
),
);
}
}