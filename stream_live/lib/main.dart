import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'cloud_service.dart';
import 'create_screen.dart';
import 'friends.dart';
import 'home_tab.dart';
import 'inbox.dart';
import 'live_battle_screen.dart';
import 'profile.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await UserSession.load();
  try {
    await CloudService.init().timeout(const Duration(seconds: 3));
  } catch (_) {}
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget screen;
    if (_showSplash) {
      screen = const _SplashScreen();
    } else if (!UserSession.isLoggedIn) {
      screen = AuthScreen(onSuccess: () => setState(() {}));
    } else {
      screen = MainShell(
        onLogout: () async {
          await UserSession.logout();
          setState(() {});
        },
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stream Live',
      theme: ThemeData(primaryColor: const Color(0xFFFE2C55), useMaterial3: true),
      home: screen,
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E10),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFF141416),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD4AF37), width: 3),
              boxShadow: [BoxShadow(color: const Color(0xFFD4AF37).withOpacity(0.3), blurRadius: 24)],
            ),
            child: const Center(
              child: Text('AB', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 36, fontWeight: FontWeight.w900)),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Stream Live', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        ]),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final VoidCallback onLogout;
  const MainShell({super.key, required this.onLogout});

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
    {'author': '@a.babashov', 'desc': 'Первый эфир в Stream Live 🔥', 'views': '1.2K', 'pin': true, 'color': const Color(0xFF3E2723)},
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
    final cleanTitle = title.isEmpty ? 'Эфир ${UserSession.displayName}' : title;
    if (isPost) {
      setState(() {
        _posts.insert(0, {
          'author': UserSession.username,
          'desc': cleanTitle,
          'views': '1',
          'pin': false,
          'color': const Color(0xFF004D40),
        });
        _tab = 4;
      });
      CloudService.publishPost(UserSession.username, cleanTitle, 0xFF004D40);
    } else {
      setState(() {
        _liveTitle = cleanTitle;
        _isLive = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLive) {
      return LiveBattleScreen(
        title: _liveTitle,
        hostName: UserSession.username,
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
        onLogout: widget.onLogout,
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
