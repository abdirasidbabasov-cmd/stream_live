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
  int _topTab = 1; // 0 = Подписки, 1 = Рекомендации
  bool _watchingOthersLive = false;
  bool _searching = false;
  final _searchCtrl = TextEditingController();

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
      'sub': true,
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
      'sub': false,
      'color': const Color(0xFF1A237E),
      'videoPath': null,
    },
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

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

    final rawFeed = [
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
        'sub': true,
        'color': p['color'],
        'videoPath': p['videoPath'],
        'commentList': p['commentList'],
      }),
      ..._recFeed,
    ];

    final q = _searchCtrl.text.trim().toLowerCase();
    final allFeed = rawFeed.where((v) {
      if (_topTab == 0 && v['sub'] != true) return false;
      if (q.isEmpty) return true;
      return (v['author'] as String).toLowerCase().contains(q) ||
          (v['desc'] as String).toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (allFeed.isEmpty)
            const Center(
              child: Text('Видео или авторы не найдены', style: TextStyle(color: Colors.white54, fontSize: 15)),
            )
          else
            PageView.builder(
              scrollDirection: Axis.vertical,
              itemCount: allFeed.length,
              itemBuilder: (ctx, i) {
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
                        padding: const EdgeInsets.fromLTRB(16, 95, 12, 24),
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
                          Padding(padding: const EdgeInsets.only(bottom: 68), child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                            GestureDetector(
                              onTap: () { if (v['live'] == true) setState(() => _watchingOthersLive = true); },
                              child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
                                Container(padding: const EdgeInsets.all(2), decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFFFF2466), width: 2)), child: const CircleAvatar(radius: 21, backgroundColor: Color(0xFF111111), child: Icon(Icons.videocam, color: Colors.white, size: 20))),
                                if (v['live'] == true) Positioned(top: -6, child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: const Color(0xFFFF2466), borderRadius: BorderRadius.circular(4)), child: const Text('Эфир', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)))),
                                Positioned(bottom: -7, child: Container(padding: const EdgeInsets.all(2), decoration: const BoxDecoration(color: Color(0xFFFF2466), shape: BoxShape.circle), child: const Icon(Icons.add, size: 12, color: Colors.white))),
                              ]),
                            ),
                            const SizedBox(height: 14),
                            _sideBtn(Icons.favorite, v['likes'], color: v['liked'] ? const Color(0xFFFF2466) : Colors.white, onTap: () => setState(() => v['liked'] = !v['liked'])),
                            _sideBtn(Icons.chat_bubble, cCount, onTap: () => openCommentsSheet(context, v, () => setState(() {}))),
                            _sideBtn(Icons.bookmark, v['saves']),
                            _sideBtn(Icons.reply, v['shares']),]),]),
                          ]),
                        ]),
                      ),
                    ],
                  ),
                );
              },
            ),
          // Компактная верхняя панель поверх полноэкранного видео
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                child: Row(
                  children: [
                    // Левый верхний угол: LIVE
                    GestureDetector(
                      onTap: () => setState(() => _watchingOthersLive = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFFFF2466), Color(0xFFFF6D00)]),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [BoxShadow(color: const Color(0xFFFF2466).withOpacity(0.5), blurRadius: 8)],
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Container(width: 6, height: 6, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
                          const SizedBox(width: 4),
                          const Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11)),
                        ]),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // По центру: Подписки | Рекомендации (или строка поиска)
                    Expanded(
                      child: _searching
                          ? Container(
                              height: 34,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(18),
border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.6)),
),
child: TextField(
controller: _searchCtrl,
autofocus: true,
onChanged: (val) => setState(() {}),
style: const TextStyle(color: Colors.white, fontSize: 13),
decoration: const InputDecoration(
hintText: 'Поиск видео и людей...',
hintStyle: TextStyle(color: Colors.white54, fontSize: 13),
border: InputBorder.none,
isDense: true,
contentPadding: EdgeInsets.symmetric(vertical: 8),
),
),
)
: Row(
mainAxisAlignment: MainAxisAlignment.center,
children: [
_topTabItem(0, 'Подписки'),
const SizedBox(width: 18),
_topTabItem(1, 'Рекомендации'),
],
),
),
const SizedBox(width: 8),
// Правый верхний угол: Поиск видео и людей
GestureDetector(
onTap: () => setState(() {
_searching = !_searching;
if (!_searching) _searchCtrl.clear();
}),
child: Container(
padding: const EdgeInsets.all(6),
decoration: BoxDecoration(
color: Colors.black.withOpacity(0.45),
shape: BoxShape.circle,
),
child: Icon(
_searching ? Icons.close_rounded : Icons.search_rounded,
color: _searching ? const Color(0xFF00F0FF) : Colors.white,
size: 23,
),
),
),
],
),
),
),
),
],
),
);
}
Widget _topTabItem(int idx, String title) {
final active = _topTab == idx;
return GestureDetector(
onTap: () => setState(() => _topTab = idx),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
Text(
title,
style: TextStyle(
color: active ? Colors.white : Colors.white60,
fontSize: 15.5,
fontWeight: active ? FontWeight.w900 : FontWeight.w600,
shadows: const [Shadow(color: Colors.black87, blurRadius: 6)],
),
),
const SizedBox(height: 3),
Container(
height: 3,
width: 26,
decoration: BoxDecoration(
gradient: active ? const LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)]) : null,
borderRadius: BorderRadius.circular(2),
),
),
],
),
);
}
}
