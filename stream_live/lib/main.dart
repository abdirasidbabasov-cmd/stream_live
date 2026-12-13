import 'voice_live_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import 'auth_screen.dart';
import 'create_screen.dart';
import 'friends.dart';
import 'home_tab.dart';
import 'inbox.dart';
import 'live_battle_screen.dart';
import 'platform_revenue.dart';
import 'profile.dart';
import 'sl_logo.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Supabase.initialize(
      url: 'https://supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.streamlive',
    );
  } catch (_) {}
  try {
    await UserSession.load();
    await PlatformRevenue.load();
  } catch (_) {}
  runApp(const StreamLiveApp());
}

class StreamLiveApp extends StatelessWidget {
  const StreamLiveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stream Live',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0B0C10),
      ),
      home: const SplashGate(),
    );
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key});

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        backgroundColor: Color(0xFF0B0C10),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SlNeonLogo(size: 105),
              SizedBox(height: 16),
              Text(
                'Stream Live',
                style: TextStyle(
                  color: Color(0xFF00F0FF),
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!UserSession.isLoggedIn) {
      return AuthScreen(onSuccess: () => setState(() {}));
    }

    return MainShell(onLogout: () async {
      await UserSession.logout();
      if (mounted) setState(() {});
    });
  }
}

class MainShell extends StatefulWidget {
  final VoidCallback onLogout;
  const MainShell({super.key, required this.onLogout});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0; // 0 = Лента, 1 = Люди, 2 = Чаты, 3 = Кабинет
  bool _navExpanded = false; // Выдвижная нижняя панель навигации
  bool _isLive = false;
  bool _isVoiceLive = false;
  String _liveTitle = 'Прямой эфир Stream Live';
  int _bal = 1000;

  final List<Map<String, dynamic>> _harem = [
    {'name': '@shaxhnoza_live', 'role': 'Главная 👑', 'age': '22', 'city': 'Алматы'},
  ];

  final List<Map<String, dynamic>> _posts = [
    {
      'author': '@Lord',
      'desc': 'Первый эфир в Stream Live 🔥',
      'views': '1,2 тыс.',
      'pin': true,
      'color': const Color(0xFF1A237E),
      'videoPath': null,
    },
    {
      'author': '@Lord',
      'desc': 'Ночной Алматы 🌃✨',
      'views': '845',
      'pin': false,
      'color': const Color(0xFF311B92),
      'videoPath': null,
    },
  ];

  void _addBal([int delta = 1000]) {
    setState(() => _bal = (_bal + delta).clamp(0, 999999999));
  }

  void _onPublish(String title, bool isPost) {
    if (isPost) {
      setState(() {
        _posts.insert(0, {
          'author': UserSession.username,
          'desc': title.isEmpty ? 'Новый пост ✨' : title,
          'views': '1',
          'pin': false,
          'color': const Color(0xFF004D40),
          'videoPath': null,
        });
        _tab = 3;
      });
    } else {
      final voice = title.startsWith('[VOICE]');
      final clean = voice ? title.substring(7).trim() : title.trim();
      setState(() {
        _isVoiceLive = voice;
        _liveTitle = clean.isEmpty ? (voice ? 'Голосовой чат ${UserSession.displayName}' : 'Прямой эфир ${UserSession.displayName}') : clean;
        _isLive = true;
      });
    }
  }

  Widget _navItem(int idx, IconData icon, String label) {
    final active = _tab == idx;
    return GestureDetector(
      onTap: () => setState(() {
        _tab = idx;
        _navExpanded = false; // Автоматически сворачиваем после выбора
      }),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: active ? const Color(0xFF00F0FF) : Colors.white60,
              size: 22,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: active ? const Color(0xFF00F0FF) : Colors.white60,
                fontSize: 10,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLive && _isVoiceLive) {
      return VoiceLiveScreen(
        title: _liveTitle,
        bal: _bal,
        onSpend: (cost) => setState(() => _bal = (_bal - cost).clamp(0, 999999999)),
        onClose: () => setState(() {
          _isLive = false;
          _isVoiceLive = false;
        }),
      );
    }

    if (_isLive) {
      return LiveBattleScreen(
        title: _liveTitle,
        bal: _bal,
        onSpend: (cost) => setState(() => _bal = (_bal - cost).clamp(0, 999999999)),
        onClose: () => setState(() => _isLive = false),
      );
    }

    final pages = [
      HomeTab(extraPosts: _posts),
      FriendsTab(
        bal: _bal,
        harem: _harem,
        onBuyHarem: () {
          if (_bal >= 500) {
            setState(() {
              _bal -= 500;
              _harem.add({'name': 'Участник #${_harem.length + 1}', 'role': 'В гареме'});
            });
          }
        },
      ),
      const InboxTab(),
      ProfileTab(
        bal: _bal,
        posts: _posts,
        harem: _harem,
        onAddBal: _addBal,
        onLogout: widget.onLogout,
      ),
    ];

    final initials = UserSession.displayName.length >= 2
        ? UserSession.displayName.substring(0, 2).toUpperCase()
        : UserSession.displayName.toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFF0B0C10),
      body: Stack(
        children: [
          IndexedStack(index: _tab, children: pages),
          // Плавающая нижняя выдвижная панель навигации, скрывающаяся в значок профиля
          Positioned(
            right: 12,
            left: _navExpanded ? 12 : null,
            bottom: 14,
            child: SafeArea(
              top: false,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                padding: EdgeInsets.symmetric(
                  horizontal: _navExpanded ? 10 : 4,
                  vertical: _navExpanded ? 6 : 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF12141E).withOpacity(0.92),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: const Color(0xFF00F0FF).withOpacity(0.55),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00F0FF).withOpacity(0.22),
                      blurRadius: 16,
                    ),
                    BoxShadow(
                      color: const Color(0xFFFF2466).withOpacity(0.22),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: _navExpanded
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _navItem(0, Icons.home_rounded, 'Лента'),
                          _navItem(1, Icons.people_alt_rounded, 'Люди'),
                          // Центральная кнопка SL Эфир
                          GestureDetector(
                            onTap: () {
                              setState(() => _navExpanded = false);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (ctx) => CreateScreen(onPublish: _onPublish),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF00F0FF), Color(0xFFFF2466)],
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.sensors_rounded, color: Colors.white, size: 17),
                                  SizedBox(width: 4),
                                  Text(
                                    'SL Эфир',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          _navItem(2, Icons.chat_bubble_rounded, 'Чаты'),
                          _navItem(3, Icons.person_rounded, 'Кабинет'),
                          // Кнопка свернуть панель обратно в иконку профиля
                          GestureDetector(
                            onTap: () => setState(() => _navExpanded = false),
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
color: Colors.white.withOpacity(0.08),
shape: BoxShape.circle,
),
child: const Icon(Icons.close_rounded, color: Colors.white70, size: 18),
),
),
],
)
: GestureDetector(
onTap: () => setState(() => _navExpanded = true),
child: Row(
mainAxisSize: MainAxisSize.min,
children: [
Container(
padding: const EdgeInsets.all(2),
decoration: const BoxDecoration(
shape: BoxShape.circle,
gradient: LinearGradient(
colors: [Color(0xFF00F0FF), Color(0xFFFF2466)],
),
),
child: CircleAvatar(
radius: 20,
backgroundColor: const Color(0xFF0E1017),
child: Text(
initials,
style: const TextStyle(
color: Colors.white,
fontWeight: FontWeight.w900,
fontSize: 13,
),
),
),
),
],
),
),
),
),
),
],
),
);
}
}
