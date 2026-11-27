import 'package:flutter/material.dart';
import 'cloud_service.dart';
import 'create_screen.dart';
import 'friends.dart';
import 'home_tab.dart';
import 'inbox.dart';
import 'live_battle_screen.dart';
import 'profile.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CloudService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AB Live',
      theme: ThemeData(primaryColor: const Color(0xFFFE2C55), useMaterial3: true),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 4;
  int _bal = 5000;
  bool _isLive = false;
  String _liveTitle = 'Эфир A.B';

  final List<Map<String, dynamic>> _harem = [
    {'name': '@alina_kz', 'role': 'Главная'},
  ];

  final List<Map<String, dynamic>> _posts = [
    {'author': '@a.babashov', 'desc': 'Первый эфир в AB Live 🔥', 'views': '1.2K', 'pin': true, 'color': const Color(0xFF3E2723)},
    {'author': '@a.babashov', 'desc': 'Ночной Алматы ✨', 'views': '845', 'pin': false, 'color': const Color(0xFF1A237E)},
    {'author': '@a.babashov', 'desc': 'Новый рекорд в PK-батле 🏆', 'views': '2.4K', 'pin': false, 'color': const Color(0xFF4A148C)},
  ];

  @override
  void initState() {
    super.initState();
    _loadCloudPosts();
  }

  Future<void> _loadCloudPosts() async {
    final cloudPosts = await CloudService.fetchPosts();
    if (cloudPosts.isNotEmpty && mounted) {
      setState(() => _posts.insertAll(0, cloudPosts));
    }
  }

  void _addBal() {
    setState(() => _bal += 2000);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Баланс пополнен на 2000 ₸! Текущий: $_bal ₸')),
    );
  }

  void _onPublish(String title, bool isPost) {
    final cleanTitle = title.isEmpty ? 'Эфир A.B' : title;
    if (isPost) {
      setState(() {
        _posts.insert(0, {
          'author': '@a.babashov',
          'desc': cleanTitle,
          'views': '1',
          'pin': false,
          'color': const Color(0xFF004D40),
        });
        _tab = 4;
      });
      CloudService.publishPost('@a.babashov', cleanTitle, 0xFF004D40);
    } else {
      setState(() {
        _liveTitle = cleanTitle;
        _isLive = true;
      });
      CloudService.sendLiveMessage('A.B', 'начал(-а) прямой эфир: $cleanTitle', isGift: true);
    }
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

    final pages = [
      HomeTab(extraPosts: _posts),
   FriendsTab(
     bal: _bal,
     users: _harem,
     onBuy: (u) {
       if (_bal >= 500) {
         setState(() {
           _bal -= 500;
           _harem.add({'name': 'Участник #$u', 'role': 'В гареме'});

         });
       } else {
         ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Недостаточно ₸! Пополните баланс в Профиле.')),
         );
       }
     },
   ),
      const SizedBox.shrink(),
      const InboxTab(),
      ProfileTab(
        bal: _bal,
        posts: _posts,
        harem: _harem,
        onAddBal: _addBal,
      ),
    ];

    return Scaffold(
      body: pages[_tab],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        type: BottomNavigationBarType.fixed,
        backgroundColor: _tab == 0 ? Colors.black : Colors.white,
        selectedItemColor: _tab == 0 ? Colors.white : Colors.black,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 10,
        unselectedFontSize: 10,
        onTap: (i) {
          if (i == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CreateScreen(onPublish: _onPublish)),
            );
          } else {
            setState(() => _tab = i);
          }
        },
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'Главная'),
          const BottomNavigationBarItem(icon: Icon(Icons.people_alt_outlined), label: 'Друзья'),
          BottomNavigationBarItem(
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: _tab == 0 ? Colors.white : Colors.black,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.add, color: _tab == 0 ? Colors.black : Colors.white, size: 20),
            ),
            label: '',
          ),
          const BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline), label: 'Входящие'),
          const BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Профиль'),
        ],
      ),
    );
  }
}
