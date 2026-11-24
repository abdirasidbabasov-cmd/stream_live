import 'package:flutter/material.dart';
import 'create_screen.dart';
import 'friends.dart';
import 'home_tab.dart';
import 'inbox.dart';
import 'live_battle_screen.dart';
import 'profile.dart';

class AppScreen extends StatefulWidget {
  const AppScreen({super.key});
  @override
  State<AppScreen> createState() => _AppScreenState();
}

class _AppScreenState extends State<AppScreen> {
  int _tab = 0, _bal = 5000;
  bool _isLive = false;
  String _liveTitle = 'A.B';

  final List<Map<String, dynamic>> _posts = [
    {'author': '@a.babashov', 'desc': 'Совесть есть, но с собой не ношу...', 'views': '242', 'pin': true, 'color': const Color(0xFF263238)},
    {'author': '@a.babashov', 'desc': 'Мудрые слова ☝️', 'views': '63', 'pin': true, 'color': const Color(0xFF4E342E)},
    {'author': '@a.babashov', 'desc': 'В барбершопе ✂️', 'views': '187', 'pin': false, 'color': const Color(0xFF1A237E)},
    {'author': '@a.babashov', 'desc': 'Рабочие будни 3', 'views': '318', 'pin': false, 'color': const Color(0xFF37474F)},
    {'author': '@a.babashov', 'desc': 'На стиле 🔥', 'views': '353', 'pin': false, 'color': const Color(0xFF4A148C)},
    {'author': '@a.babashov', 'desc': 'Ночной город 🚗', 'views': '132', 'pin': false, 'color': const Color(0xFF0D47A1)},
  ];

  final List<Map<String, dynamic>> _users = [
    {'name': '@alina_kz', 'price': 1500, 'bought': true, 'color': const Color(0xFF880E4F)},
    {'name': '@diana_star', 'price': 2500, 'bought': false, 'color': const Color(0xFF4A148C)},
    {'name': '@madina_vip', 'price': 4000, 'bought': false, 'color': const Color(0xFF0D47A1)},
    {'name': '@aigerim_02', 'price': 2000, 'bought': false, 'color': const Color(0xFF004D40)},
    {'name': '@zarina_kz', 'price': 3000, 'bought': false, 'color': const Color(0xFFE65100)},
    {'name': '@karina_top', 'price': 1800, 'bought': false, 'color': const Color(0xFF311B92)},
  ];

  void _openCreate() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => CreateScreen(
      onPublish: (title, isVideo) => setState(() {
        if (isVideo) {
          _posts.insert(0, {'author': '@a.babashov', 'desc': title.isEmpty ? 'Новое видео 🎬' : title, 'views': '1', 'pin': false, 'color': const Color(0xFF006064)});
          _isLive = false;
          _tab = 3;
        } else {
          _liveTitle = title.isEmpty ? 'A.B' : title;
          _isLive = true;
          _tab = 0;
        }
      }),
    )));
  }

  @override
  Widget build(BuildContext context) {
    if (_isLive) {
      return LiveBattleScreen(
        title: _liveTitle,
        bal: _bal,
        onSpend: (cost) => setState(() => _bal -= cost),
        onClose: () => setState(() => _isLive = false),
      );
    }

    final harem = _users.where((u) => u['bought'] == true).toList();
    final isLight = _tab >= 2;
    final pages = [
      HomeTab(extraPosts: _posts),
      FriendsTab(bal: _bal, users: _users, onBuy: (i) { final u = _users[i]; if (!u['bought'] && _bal >= (u['price'] as int)) setState(() { _bal -= (u['price'] as int); u['bought'] = true; }); }),
      const InboxTab(),
      ProfileTab(bal: _bal, posts: _posts, harem: harem, onAddBal: () => setState(() => _bal += 1000)),
    ];

    return Scaffold(
      body: pages[_tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab, type: BottomNavigationBarType.fixed,
        backgroundColor: isLight ? Colors.white : Colors.black,
        selectedItemColor: isLight ? Colors.black : Colors.white,
        unselectedItemColor: Colors.grey,
        onTap: (i) => setState(() => _tab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Главная'),
          BottomNavigationBarItem(icon: Icon(Icons.people_outline), label: 'Друзья'),
          BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Входящие'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Профиль'),
        ],
      ),
      floatingActionButton: GestureDetector(
        onTap: _openCreate,
        child: Container(
          width: 44, height: 30,
          decoration: BoxDecoration(color: isLight ? Colors.black : Colors.white, borderRadius: BorderRadius.circular(8)),
          child: Icon(Icons.add, color: isLight ? Colors.white : Colors.black, size: 22),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
