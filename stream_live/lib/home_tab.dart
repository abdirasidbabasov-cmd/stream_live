import 'package:flutter/material.dart';
import 'live_viewer_screen.dart';
import 'local_video_player.dart';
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

  final List<Map<String, dynamic>> _recFeed = [
    {
      'author': 'LOGOVO',
      'desc': 'Благодарю за подписку брат 👏',
      'headline': 'ПЕРВЫЙ В КАЗАХСТАНЕ\nКОМПЬЮТЕРНЫЙ РЕТРО КЛУБ\nБЕСПЛАТНЫЙ ТОЛЬКО ДЛЯ ОЛДОВ',
      'schedule': 'ЭФИР В STREAM LIVE\n20:00 - 23:00',
      'likes': '11,7 тыс.',
      'liked': false,
      'comments': '760',
      'saves': '965',
      'shares': '2446',
      'live': true,
      'color': const Color(0xFF3E2723),
      'videoPath': null,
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
      'videoPath': null,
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

  @override
  Widget build(BuildContext context) {
    if (_watchingOthersLive) {
      return LiveViewerScreen(onClose: () => setState(() => _watchingOthersLive = false));
    }

    final allFeed = [
      ...widget.extraPosts.where((p) => p['pin'] != true).map((p) => {
        'author': p['author'],
        'desc': p['desc'],
        'headline': p['videoPath'] != null ? '' : p['desc'],
        'schedule': '',
        'likes': p['views'] ?? '10',
        'liked': false,
        'comments': '3',
        'saves': '1',
        'shares': '0',
        'live': false,
        'color': p['color'],
        'videoPath': p['videoPath'],
        'commentList': p['commentList'],
      }),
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
            final videoPath = v['videoPath'] as String?;
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [v['color'] as Color, Colors.black],
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (videoPath != null) LocalVideoPlayer(path: videoPath),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 90, 12, 95),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if ((v['headline'] as String).isNotEmpty)
                          Center(child: Text(v['headline'], textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, shadows: [Shadow(color: Colors.black, blurRadius: 8)]))),
                        const SizedBox(height: 95),
                        if ((v['schedule'] as String).isNotEmpty)
                          Center(child: Text(v['schedule'], textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold))),
                        const SizedBox(height: 24),
                        Text(v['author'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, shadows: [Shadow(color: Colors.black, blurRadius: 6)])),
                        const SizedBox(height: 4),
                        Text(v['desc'], style: const TextStyle(color: Colors.white, fontSize: 13, shadows: [Shadow(color: Colors.black, blurRadius: 6)])),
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
                  ),
                ],
              ),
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
              Text('Рекомендации', style: TextStyle(color: _topTab == 1 ? Colors.white : Colors.white60, fontSize: 16, fontWeight: FontWeight.bold)),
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
