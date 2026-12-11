import 'platform_revenue.dart';
import "package:flutter/material.dart";
import "auth_screen.dart";
import "cloud_service.dart";
import "create_screen.dart";
import "friends.dart";
import "home_tab.dart";
import "inbox.dart";
import "live_battle_screen.dart";
import "profile.dart";
import "sl_logo.dart";

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
    _boot();
  }

  Future<void> _boot() async {
    try { await UserSession.load(); await PlatformRevenue.load(); } catch (_) {}
    CloudService.init().catchError((_) {});
    await Future.delayed(const Duration(milliseconds: 1200));
    if (mounted) setState(() => _showSplash = false);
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
      title: "Stream Live",
      theme: ThemeData(primaryColor: const Color(0xFFFE2C55), useMaterial3: true),
      home: screen,
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0E0E12),
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SlNeonLogo(size: 100),
          SizedBox(height: 18),
          Text("Stream Live", style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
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
  int _bal = 1000;
  bool _isLive = false;
  String _liveTitle = "Эфир A.B";

  final List<Map<String, dynamic>> _harem = [
    {"name": "@alina_kz", "role": "Главная"},
  ];

  final List<Map<String, dynamic>> _posts = [
    {"author": "@a.babashov", "desc": "Первый эфир в Stream Live 🔥", "views": "1.2K", "pin": true, "color": const Color(0xFF3E2723)},
    {"author": "@a.babashov", "desc": "Ночной Алматы ✨", "views": "845", "pin": false, "color": const Color(0xFF1A237E)},
    {"author": "@a.babashov", "desc": "Новый рекорд в PK-батле 🏆", "views": "2.4K", "pin": false, "color": const Color(0xFF4A148C)},
  ];

  void _addBal([int amount = 1000]) {
    setState(() => _bal += amount);
  }

  void _onPublish(String title, bool isPost, {String? videoPath}) {
    final cleanTitle = title.isEmpty ? "Эфир ${UserSession.displayName}" : title;
    if (isPost) {
      setState(() {
        _posts.insert(0, {
          "author": UserSession.username,
          "desc": cleanTitle,
          "views": "1",
          "pin": false,
          "color": const Color(0xFF004D40), "videoPath": videoPath,
        });
        _tab = 4;
      });
    } else {
      setState(() {
        _liveTitle = cleanTitle;
        _isLive = true;
      });
    }
  }

  Widget _navBtn(int idx, IconData icon, String label) {
    final active = _tab == idx;
    return GestureDetector(
      onTap: () => setState(() => _tab = idx),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: active ? const Color(0xFF00F0FF) : Colors.white54, size: 22),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: active ? Colors.white : Colors.white54,
            fontSize: 10,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ]),
    );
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
        harem: _harem,
        onBuyHarem: () => buy(0),
      ),
          if (_bal >= 500) {
            setState(() {
              _bal -= 500;
              PlatformRevenue.recordTransaction(title: 'Покупка в Гареме', totalNeon: 500);
              _harem.add({"name": "Участник #$u", "role": "В гареме"});
            });
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Недостаточно ₸! Пополните баланс в Профиле.")),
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
      backgroundColor: const Color(0xFF0B0C10),
      extendBody: true,
      body: pages[_tab],
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF141620).withOpacity(0.96),
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Colors.white12),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 18)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navBtn(0, Icons.home_rounded, "Лента"),
              _navBtn(1, Icons.people_alt_outlined, "Люди"),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => CreateScreen(onPublish: _onPublish)),
                ),
                child: const Column(mainAxisSize: MainAxisSize.min, children: [
                  SlNeonLogo(size: 42),
                  SizedBox(height: 2),
                  Text("Эфир", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ]),
              ),
              _navBtn(3, Icons.chat_bubble_outline_rounded, "Чаты"),
              _navBtn(4, Icons.person_outline_rounded, "Кабинет"),
            ],
          ),
        ),
      ),
    );
  }
}
