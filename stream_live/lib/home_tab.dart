import 'package:flutter/material.dart';
import 'post_widgets.dart';

class HomeTab extends StatefulWidget {
  final List<Map<String, dynamic>> extraPosts;
  const HomeTab({super.key, required this.extraPosts});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  int _topTab = 1;
  bool _watchingOthersLive = false;

  final List<Map<String, dynamic>> _otherLives = [
    {
      'streamer': 'LOGOVO_CLUB',
      'title': 'Ночной турнир по CS 1.6 🔥',
      'viewers': '1 420',
      'color': const Color(0xFF3E2723),
      'msgs': ['@arman: За кого болеем?', '@diana_star: Топ стрим! ❤️', '@ruslan_01: Го катку!'],
    },
    {
      'streamer': '@alina_kz',
      'title': 'Общаемся, задавайте вопросы 💬',
      'viewers': '865',
      'color': const Color(0xFF4A148C),
      'msgs': ['@madina_vip: Привет красавица ✨', '@user99: Передай привет Алматы!'],
    },
  ];

  final List<Map<String, dynamic>> _recFeed = [
    {
      'author': 'LOGOVO',
      'desc': 'Благодарю за подписку брат 👏',
      'headline': 'ПЕРВЫЙ В КАЗАХСТАНЕ\nКОМПЬЮТЕРНЫЙ РЕТРО КЛУБ\nБЕСПЛАТНЫЙ ТОЛЬКО ДЛЯ ОЛДОВ',
      'schedule': 'ЭФИР В ТИК ТОК С КЛУБА\n20:00 - 23:00',
      'likes': '11,7 тыс.',
      'liked': false,
      'comments': '760',
      'saves': '965',
      'shares': '2446',
      'live': true,
      'color': const Color(0xFF3E2723),
    },
    {
      'author': '@auto_kz',
      'desc': 'LED-лампы H7 — яркий свет ночью 🚗💡',
      'headline': 'ТОП АВТОСВЕТ\nВ АЛМАТЫ 2026',
      'schedule': 'ЗАКАЗ В ШАПКЕ ПРОФИЛЯ',
      'likes': '4,2 тыс.',
      'liked': true,
      'comments': '148',
      'saves': '512',
      'shares': '390',
      'live': false,
      'color': const Color(0xFF1A237E),
    },
  ];

  Widget _sideBtn(IconData ic, String label, {Color color = Colors.white, VoidCallback? onTap}) => GestureDetector(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(children: [
        Icon(ic, color: color, size: 30, shadows: const [Shadow(color: Colors.black54, blurRadius: 6)]),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
      ]),
    ),
  );

  Widget _buildOtherLivesView() {
    final msgCtrl = TextEditingController();
    return Scaffold(
      backgroundColor: Colors.black,
      body: PageView.builder(
        scrollDirection: Axis.vertical,
        itemCount: _otherLives.length,
        itemBuilder: (_, i) {
          final st = _otherLives[i];
          return Container(
            decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [st['color'], Colors.black])),
            padding: const EdgeInsets.fromLTRB(16, 44, 16, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                CircleAvatar(radius: 18, backgroundColor: Colors.pinkAccent, child: Text((st['streamer'] as String).toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                const SizedBox(width: 8),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(st['streamer'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(st['title'], style: const TextStyle(color: Colors.white70, fontSize: 11), overflow: TextOverflow.ellipsis),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [const Icon(Icons.visibility, color: Colors.white, size: 13), const SizedBox(width: 4), Text(st['viewers'], style: const TextStyle(color: Colors.white, fontSize: 11))]),
                ),
                IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => setState(() => _watchingOthersLive = false)),
              ]),
              const Spacer(),
              ...(st['msgs'] as List<String>).map((m) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(m, style: const TextStyle(color: Colors.white, fontSize: 13)))),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: msgCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(hintText: 'Написать в эфир...', hintStyle: TextStyle(color: Colors.white54), isDense: true))),
                IconButton(icon: const Icon(Icons.send, color: Color(0xFFFE2C55)), onPressed: () { if (msgCtrl.text.isNotEmpty) setState(() => (st['msgs'] as List<String>).add('@a.babashov: ${msgCtrl.text}')); }),
              ]),
            ]),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_watchingOthersLive) return _buildOtherLivesView();
    final allFeed = [
      ...widget.extraPosts.where((p) => p['pin'] != true).map((p) => {'author': p['author'], 'desc': p['desc'], 'headline': p['desc'], 'schedule': '', 'likes': p['views'] ?? '10', 'liked': false, 'comments': '3', 'saves': '1', 'shares': '0', 'live': false, 'color': p['color'], 'commentList': p['commentList']}),
      ..._recFeed,
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: allFeed.length,
          itemBuilder: (_, i) {
            final v = allFeed[i];
            final cCount = '${(v['commentList'] as List?)?.length ?? v['comments']}';
            return Container(
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [v['color'], Colors.black])),
              padding: const EdgeInsets.fromLTRB(16, 90, 12, 16),
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Center(child: Text(v['headline'], textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, shadows: [Shadow(color: Colors.black, blurRadius: 8)]))),
                  const SizedBox(height: 95),
                  if ((v['schedule'] as String).isNotEmpty) Center(child: Text(v['schedule'], textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))),
                  const SizedBox(height: 24),
                  Text(v['author'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(v['desc'], style: const TextStyle(color: Colors.white, fontSize: 13)),
                ])),
                Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  GestureDetector(
                    onTap: () { if (v['live'] == true) setState(() => _watchingOthersLive = true); },
                    child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                      Container(padding: const EdgeInsets.all(2), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFFE2C55), width: 2)), child: const CircleAvatar(radius: 21, backgroundColor: Color(0xFF111111), child: Icon(Icons.videocam, color: Colors.white, size: 20))),
                      if (v['live'] == true) Positioned(top: -6, child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: const Color(0xFFFE2C55), borderRadius: BorderRadius.circular(4)), child: const Text('Эфир', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)))),
                      Positioned(bottom: -7, child: Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(color: Color(0xFFFE2C55), shape: BoxShape.circle), child: const Icon(Icons.add, size: 12, color: Colors.white))),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  _sideBtn(Icons.favorite, v['likes'], color: v['liked'] ? const Color(0xFFFE2C55) : Colors.white, onTap: () => setState(() => v['liked'] = !v['liked'])),
                  _sideBtn(Icons.chat_bubble, cCount, onTap: () => openCommentsSheet(context, v, () => setState(() {}))),
                  _sideBtn(Icons.bookmark, v['saves']),
                  _sideBtn(Icons.reply, v['shares']),
                ]),
              ]),
            );
          },
        ),
        SafeArea(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(children: [
            GestureDetector(
              onTap: () => setState(() => _watchingOthersLive = true),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(border: Border.all(color: Colors.white, width: 1.5), borderRadius: BorderRadius.circular(5)), child: const Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11))),
            ),
            const Spacer(),
            GestureDetector(onTap: () => setState(() => _topTab = 0), child: Text('Подписки', style: TextStyle(color: _topTab == 0 ? Colors.white : Colors.white60, fontSize: 16, fontWeight: FontWeight.bold))),
            const SizedBox(width: 16),
            GestureDetector(onTap: () => setState(() => _topTab = 1), child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (_topTab == 1) Container(margin: const EdgeInsets.only(top: 3), height: 2.5, width: 26, color: Colors.white),
            ])),
            const Spacer(),
            const Icon(Icons.search, color: Colors.white, size: 26),
          ]),
        )),
      ]),
    );
  }
}
