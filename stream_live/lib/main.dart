import 'package:flutter/material.dart';

void main() => runApp(
  const MaterialApp(debugShowCheckedModeBanner: false, home: AppScreen()),
);

class AppScreen extends StatefulWidget {
  const AppScreen({super.key});
  @override
  State<AppScreen> createState() => _AppScreenState();
}

class _AppScreenState extends State<AppScreen> {
  int _tab = 1, _bal = 5000;
  bool _isLive = false, _inBattle = false;
  String _myName = '@my_account', _liveTitle = 'Вечерний эфир 🔥';
  final List<String> _chat = ['@arman: Привет! 👋', '@alina_kz: Топ эфир ❤️'];
  final List<Map<String, dynamic>> _posts = [
    {
      'author': '@auto_kz',
      'desc': 'LED-лампы H7 🚗💡',
      'color': const Color(0xFF1A237E),
    },
    {
      'author': '@style_kz',
      'desc': 'Худи оверсайз 🔥',
      'color': const Color(0xFF4A148C),
    },
  ];
  final List<Map<String, dynamic>> _users = [
    {
      'name': '@alina_kz',
      'price': 1500,
      'bought': true,
      'photo': 'https://unsplash.com',
      'color': const Color(0xFF880E4F),
    },
    {
      'name': '@diana_star',
      'price': 2500,
      'bought': false,
      'photo': 'https://unsplash.com',
      'color': const Color(0xFF4A148C),
    },
    {
      'name': '@madina_vip',
      'price': 4000,
      'bought': false,
      'photo': 'https://unsplash.com',
      'color': const Color(0xFF0D47A1),
    },
    {
      'name': '@aigerim_02',
      'price': 2000,
      'bought': false,
      'photo': 'https://unsplash.com',
      'color': const Color(0xFF004D40),
    },
    {
      'name': '@zarina_kz',
      'price': 3000,
      'bought': false,
      'photo': 'https://unsplash.com',
      'color': const Color(0xFFE65100),
    },
    {
      'name': '@karina_top',
      'price': 1800,
      'bought': false,
      'photo': 'https://unsplash.com',
      'color': const Color(0xFF311B92),
    },
  ];

  void _openCreate() {
    final ctrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C1C),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Создать контент',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextField(
              controller: ctrl,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Описание видео или тема эфира...',
                hintStyle: TextStyle(color: Colors.white54),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                    ),
                    onPressed: () {
                      setState(() {
                        _posts.insert(0, {
                          'author': _myName,
                          'desc': ctrl.text.isEmpty
                              ? 'Новое видео 🎬'
                              : ctrl.text,
                          'color': const Color(0xFF006064),
                        });
                        _isLive = false;
                        _tab = 0;
                      });
                      Navigator.pop(ctx);
                    },
                    child: const Text(
                      'Выложить видео 🎬',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                    ),
                    onPressed: () {
                      setState(() {
                        if (ctrl.text.isNotEmpty) _liveTitle = ctrl.text;
                        _isLive = true;
                        _tab = 0;
                      });
                      Navigator.pop(ctx);
                    },
                    child: const Text(
                      'Начать эфир 🔴',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(Map<String, dynamic> u, {bool harem = false}) => ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: u['color'] as Color,
          child: Image.network(
            u['photo'],
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.person, size: 40, color: Colors.white54),
          ),
        ),
        Positioned(
          left: 4,
          right: 4,
          bottom: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                u['name'],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              if (!harem)
                SizedBox(
                  height: 22,
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: u['bought']
                          ? Colors.green
                          : Colors.pinkAccent,
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () {
                      if (!u['bought'] && _bal >= (u['price'] as int))
                        setState(() {
                          _bal -= (u['price'] as int);
                          u['bought'] = true;
                        });
                    },
                    child: Text(
                      u['bought'] ? 'В гареме' : '${u['price']} ₸',
                      style: const TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final chatCtrl = TextEditingController();
    final harem = _users.where((u) => u['bought'] == true).toList();
    final pages = [
      _isLive
          ? Container(
              color: Colors.black,
              padding: const EdgeInsets.fromLTRB(16, 40, 16, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text(
                        '🔴 LIVE ',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          _liveTitle,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.flash_on, color: Colors.amber),
                        onPressed: () => setState(() => _inBattle = !_inBattle),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => setState(() => _isLive = false),
                      ),
                    ],
                  ),
                  if (_inBattle)
                    const LinearProgressIndicator(
                      value: 0.6,
                      color: Colors.pinkAccent,
                      backgroundColor: Colors.blueAccent,
                      minHeight: 8,
                    ),
                  const Spacer(),
                  SizedBox(
                    height: 90,
                    child: ListView.builder(
                      itemCount: _chat.length,
                      itemBuilder: (_, i) => Text(
                        _chat[i],
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: chatCtrl,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: () {
                          if (chatCtrl.text.isNotEmpty)
                            setState(() => _chat.add('@вы: ${chatCtrl.text}'));
                        },
                      ),
                    ],
                  ),
                ],
              ),
            )
          : PageView.builder(
              scrollDirection: Axis.vertical,
              itemCount: _posts.length,
              itemBuilder: (_, i) => Container(
                color: _posts[i]['color'] as Color,
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_posts[i]['author']}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${_posts[i]['desc']}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
      // Поиск анкет в 3 столбца
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
              childAspectRatio: 0.7,
            ),
            itemCount: _users.length,
            itemBuilder: (_, i) => _card(_users[i]),
          ),
        ),
      ),
      const SizedBox(),
      const Center(
        child: Text(
          '🔔 Входящие: События и Личные чаты',
          style: TextStyle(color: Colors.white),
        ),
      ),
      SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            Center(
              child: Text(
                '$_myName • Кошелёк: $_bal ₸',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            ExpansionTile(
              title: Text(
                'Мой гарем (${harem.length}) 💖',
                style: const TextStyle(color: Colors.pinkAccent),
              ),
              children: [
                SizedBox(
                  height: 140,
                  child: GridView.builder(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 6,
                        ),
                    itemCount: harem.length,
                    itemBuilder: (_, i) => _card(harem[i], harem: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Мои видео (${_posts.length}) 🎬',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: _posts.length,
              itemBuilder: (_, i) => Container(
                color: _posts[i]['color'] as Color,
                child: const Icon(Icons.play_arrow, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: pages[_tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => i == 2 ? _openCreate() : setState(() => _tab = i),
        backgroundColor: Colors.black,
        selectedItemColor: Colors.pinkAccent,
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Лента'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Поиск'),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_box, size: 32, color: Colors.white),
            label: '',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Входящие',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Профиль'),
        ],
      ),
    );
  }
}
