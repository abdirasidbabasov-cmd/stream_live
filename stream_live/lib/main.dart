import 'package:flutter/material.dart';
import 'screens.dart';

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: AppScreen()));

class AppScreen extends StatefulWidget {
  const AppScreen({super.key});
  @override
  State<AppScreen> createState() => _AppScreenState();
}

class _AppScreenState extends State<AppScreen> {
  int _tab = 0, _bal = 5000, _myScore = 0, _oppScore = 0;
  bool _isLive = false, _inBattle = false, _isPrivate = false, _liveGiftsOn = true, _liveCommentsOn = true;
  String _myName = '@my_account', _myCity = 'Алматы', _myBio = 'Снимаю видео и веду эфиры 🎬', _liveTitle = 'Прямой эфир из Алматы 🔥';
  final List<String> _chat = ['@arman: Привет! 👋', '@alina_kz: Топ эфир ❤️'];

  final List<Map<String, dynamic>> _posts = [
    {'author': '@auto_kz', 'desc': 'LED-лампы H7 🚗💡', 'color': const Color(0xFF1A237E)},
    {'author': '@style_kz', 'desc': 'Худи оверсайз 🔥', 'color': const Color(0xFF4A148C)},
  ];

  final List<Map<String, dynamic>> _users = [
    {'name': '@alina_kz', 'city': 'Алматы', 'price': 1500, 'bought': true, 'photo': 'https://unsplash.com', 'color': const Color(0xFF880E4F), 'msgs': ['Привет! 😊']},
    {'name': '@diana_star', 'city': 'Астана', 'price': 2500, 'bought': false, 'photo': 'https://unsplash.com', 'color': const Color(0xFF4A148C), 'msgs': ['Хей! ✨']},
    {'name': '@madina_vip', 'city': 'Шымкент', 'price': 4000, 'bought': false, 'photo': 'https://unsplash.com', 'color': const Color(0xFF0D47A1), 'msgs': ['Салем! 💖']},
  ];

  // Исправленное меню создания с SafeArea и отступом над клавиатурой (viewInsets)
  void _openCreateMenu() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1C1C1C),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 20, 16, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Создать контент', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),
              TextField(
                controller: ctrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Описание видео или тема эфира...',
                  hintStyle: const TextStyle(color: Colors.white54),
                  filled: true,
                  fillColor: Colors.white12,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.symmetric(vertical: 14)),
                      icon: const Icon(Icons.videocam, color: Colors.white),
                      label: const Text('Выложить видео', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        setState(() {
                          _posts.insert(0, {'author': _myName, 'desc': ctrl.text.isEmpty ? 'Новый ролик 🎬' : ctrl.text, 'color': const Color(0xFF004D40)});
                          _isLive = false;
                          _tab = 0;
                        });
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 14)),
                      icon: const Icon(Icons.sensors, color: Colors.white),
                      label: const Text('Начать эфир', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        setState(() {
                          if (ctrl.text.isNotEmpty) _liveTitle = ctrl.text;
                          _isLive = true;
                          _tab = 0;
                        });
                        Navigator.pop(ctx);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSettings() {
    final nameCtrl = TextEditingController(text: _myName);
    final bioCtrl = TextEditingController(text: _myBio);
    final cityCtrl = TextEditingController(text: _myCity);
    Navigator.push(context, MaterialPageRoute(builder: (_) => StatefulBuilder(builder: (ctx, setSet) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: const Color(0xFF1E1E1E), title: const Text('Настройки профиля', style: TextStyle(color: Colors.white))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(controller: nameCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Никнейм', labelStyle: TextStyle(color: Colors.white54))),
            TextField(controller: bioCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'О себе', labelStyle: TextStyle(color: Colors.white54))),
            TextField(controller: cityCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Город', labelStyle: TextStyle(color: Colors.white54))),
            SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Приватный аккаунт 🔒', style: TextStyle(color: Colors.white)), value: _isPrivate, activeColor: Colors.pinkAccent, onChanged: (v) => setSet(() => _isPrivate = v)),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.pinkAccent, padding: const EdgeInsets.all(14)),
              onPressed: () {
                setState(() {
                  if (nameCtrl.text.isNotEmpty) _myName = nameCtrl.text.trim();
                  _myBio = bioCtrl.text.trim();
                  if (cityCtrl.text.isNotEmpty) _myCity = cityCtrl.text.trim();
                });
                Navigator.pop(ctx);
              },
              child: const Text('Сохранить', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    ))));
  }

  void _openChat(Map<String, dynamic> user) {
    final ctrl = TextEditingController();
    final List<String> msgs = user['msgs'];
    Navigator.push(context, MaterialPageRoute(builder: (_) => StatefulBuilder(builder: (ctx, setChat) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: const Color(0xFF1E1E1E), title: Text(user['name'], style: const TextStyle(color: Colors.white))),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: ListView.builder(itemCount: msgs.length, itemBuilder: (_, i) => ListTile(title: Text(msgs[i], style: TextStyle(color: msgs[i].startsWith('Вы:') ? Colors.pinkAccent : Colors.white))))),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(child: TextField(controller: ctrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Написать...', hintStyle: TextStyle(color: Colors.white54)))),
                  IconButton(icon: const Icon(Icons.send, color: Colors.pinkAccent), onPressed: () { if (ctrl.text.isNotEmpty) { setChat(() => msgs.add('Вы: ${ctrl.text}')); setState(() {}); ctrl.clear(); } }),
                ],
              ),
            ),
          ],
        ),
      ),
    ))));
  }

  @override
  Widget build(BuildContext context) {
    final chatCtrl = TextEditingController();
    final liveView = SafeArea(
      child: Container(
        color: Colors.black,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(6)), child: const Text('🔴 LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                const SizedBox(width: 8),
                Expanded(child: Text(_liveTitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => setState(() => _isLive = false)),
              ],
            ),
            if (_inBattle)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('Вы: $_myScore ⚡', style: const TextStyle(color: Colors.lightBlueAccent, fontWeight: FontWeight.bold)),
                    const Text('VS', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                    Text('Соперник: $_oppScore 🔥', style: const TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            const Spacer(),
            if (_liveCommentsOn)
              SizedBox(height: 110, child: ListView.builder(itemCount: _chat.length, itemBuilder: (_, i) => Text(_chat[i], style: const TextStyle(color: Colors.white)))),
            Row(
              children: [
                if (_liveCommentsOn)
                  Expanded(child: TextField(controller: chatCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Чат эфира...', hintStyle: TextStyle(color: Colors.white54)))),
                if (_liveCommentsOn)
                  IconButton(icon: const Icon(Icons.send, color: Colors.white), onPressed: () { if (chatCtrl.text.isNotEmpty) setState(() => _chat.add('@вы: ${chatCtrl.text}')); }),
                IconButton(icon: Icon(_inBattle ? Icons.cancel : Icons.flash_on, color: Colors.amber), onPressed: () => setState(() { _inBattle = !_inBattle; _myScore = 0; _oppScore = 0; })),
                if (_liveGiftsOn)
                  IconButton(icon: const Icon(Icons.card_giftcard, color: Colors.pinkAccent), onPressed: () { if (_bal >= 500) setState(() { _bal -= 500; _myScore += 500; _oppScore += 300; _chat.add('🎁 Подарок 500 ₸'); }); }),
              ],
            ),
          ],
        ),
      ),
    );

    final feedView = Stack(
      children: [
        PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: _posts.length,
          itemBuilder: (_, i) => Container(
            color: _posts[i]['color'] as Color,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_posts[i]['author']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                Text('${_posts[i]['desc']}', style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
        Positioned(
          top: 40,
          left: 16,
          child: GestureDetector(
            onTap: () => setState(() => _isLive = true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(8)),
              child: const Text('🔴 LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ),
        ),
      ],
    );

    final pages = [
      _isLive ? liveView : feedView,
      OtherTabs.buildSearch(_users, _bal, (u) { if (_bal >= (u['price'] as int)) setState(() { _bal -= (u['price'] as int); u['bought'] = true; }); }, _openChat),
      const SizedBox(),
      OtherTabs.buildInbox(_users, _openChat),
      OtherTabs.buildProfile(name: _myName, bio: _myBio, city: _myCity, isPrivate: _isPrivate, bal: _bal, onAddBal: () => setState(() => _bal += 2000), onOutBal: () => setState(() => _bal -= 1000), onSettings: _openSettings, harem: _users.where((u) => u['bought'] == true).toList(), posts: _posts, onChat: _openChat),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: pages[_tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => i == 2 ? _openCreateMenu() : setState(() => _tab = i),
        backgroundColor: Colors.black,
        selectedItemColor: Colors.pinkAccent,
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Лента'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Поиск'),
          BottomNavigationBarItem(icon: Icon(Icons.add_box, size: 34, color: Colors.white), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Входящие'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Профиль'),
        ],
      ),
    );
  }
}
