import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'auth_screen.dart';
import 'platform_revenue.dart';
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'cloud_service.dart';
import 'live_camera_view.dart';
import 'dart:math';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:flutter/services.dart';
import 'livekit_service.dart';
import 'live_reactions.dart';
import 'live_reactions.dart';

class LiveBattleScreen extends StatefulWidget {
  final String title;
  final String hostName;
  final int bal;
  final Function(int cost) onSpend;
  final VoidCallback onClose;

  const LiveBattleScreen({
    super.key,
    required this.title,
    this.hostName = '@a.babashov',
    required this.bal,
    required this.onSpend,
    required this.onClose,
  });

  @override
  State<LiveBattleScreen> createState() => _LiveBattleScreenState();
}

class _LiveBattleScreenState extends State<LiveBattleScreen> {
  bool _isPkBattle = false, _x3Active = true, _lkConnected = false, _showStickerWheel = false, _showEmojiBar = false;
  int _emojiSeq = 0, _shares = 24;
  final List<FloatingEmojiItem> _floatingEmojis = [];
  VideoPlayerController? _player;
  bool _isPlayingMusic = false;
  double _musicVolume = 0.75;
  String _currentTrackName = '';
  String _currentTrackPath = '';
  final List<Map<String, String>> _myTracks = [];
  final List<Map<String, dynamic>> _chat = [];
  String? _activeGiftBanner;
  final TextEditingController _msgCtrl = TextEditingController();
  void _openGifts() {
    final gifts = [
      {'name': 'Роза 🌹', 'cost': 50, 'pts': 100},
      {'name': 'Сердце 💖', 'cost': 200, 'pts': 500},
      {'name': 'Корона 👑', 'cost': 500, 'pts': 1500},
      {'name': 'Спорткар 🏎️', 'cost': 1500, 'pts': 5000},
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1C),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Подарки • Баланс: ${widget.bal} ⚡ NEON', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: gifts.map((g) => GestureDetector(
                onTap: () { Navigator.pop(ctx); _sendGift(g['name'] as String, g['cost'] as int, g['pts'] as int); },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(14)),
                  child: Column(children: [
                    Text(g['name'] as String, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('${g['cost']} ⚡ NEON', style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.w700)),
                  ]),
                ),
              )).toList(),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14)),
    child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
  );

  Widget _buildHostVideo() {
    final pub = _lkRoom?.localParticipant?.videoTrackPublications.firstOrNull;
    final track = pub?.track;
    if (_lkConnected && track != null) {
      return VideoTrackRenderer(track, fit: VideoViewFit.cover);
    }
    return LiveCameraView(lensIndex: _lensIndex, releaseOnDispose: true);
  }

  void _spawnHeart() {
    final id = DateTime.now().microsecondsSinceEpoch + _rnd.nextInt(999);
    final colors = [const Color(0xFFFE2C55), Colors.pinkAccent, Colors.amber, Colors.purpleAccent, Colors.cyanAccent];
    setState(() {
      _likes++;
      _hearts.add({'id': id, 'right': 16.0 + _rnd.nextInt(45), 'color': colors[_rnd.nextInt(colors.length)]});
    });
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) setState(() => _hearts.removeWhere((h) => h['id'] == id));
    });
  }

  void _sendGift(String name, int cost, int pts) {
    if (widget.bal < cost) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Недостаточно ⚡ NEON! Пополните баланс в Профиле.')));
      return;
    }
    widget.onSpend(cost);
    PlatformRevenue.recordTransaction(title: 'Подарок в прямом эфире', totalNeon: cost);
    final gained = (_isPkBattle && _x3Active) ? pts * 3 : pts;
    setState(() {
      if (_isPkBattle) _leftScore += gained;
      if (_galleryCount < 14) _galleryCount++;
      _activeGiftBanner = '${widget.hostName} отправил(-а) $name (+$gained)';
    });
    CloudService.sendLiveMessage(widget.hostName, 'отправил(-а) Подарок «$name» (+$gained)', isGift: true);
    for (int i = 0; i < 4; i++) {
      Future.delayed(Duration(milliseconds: i * 120), _spawnHeart);
    }
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _activeGiftBanner = null);
    });
  }
  void _openGifts() {
    final gifts = [
      {'name': 'Роза 🌹', 'cost': 50, 'pts': 100},
      {'name': 'Сердце 💖', 'cost': 200, 'pts': 500},
      {'name': 'Корона 👑', 'cost': 500, 'pts': 1500},
      {'name': 'Спорткар 🏎️', 'cost': 1500, 'pts': 5000},
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1C),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Подарки • Баланс: ${widget.bal} ⚡ NEON', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: gifts.map((g) => GestureDetector(
                onTap: () { Navigator.pop(ctx); _sendGift(g['name'] as String, g['cost'] as int, g['pts'] as int); },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(14)),
                  child: Column(children: [
                    Text(g['name'] as String, style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    Text('${g['cost']} ⚡ NEON', style: const TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.w700)),
                  ]),
                ),
              )).toList(),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14)),
    child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
  );

  
  @override
  Widget build(BuildContext context) {
    final total = (_leftScore + _rightScore).clamp(1, 9999999);
    final ratio = (_leftScore / total).clamp(0.15, 0.85);
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _spawnHeart,
        child: Stack(fit: StackFit.expand, children: [
          if (!_isPkBattle) _buildHostVideo(),LiveReactionsLayer(items:_floatingEmojis,onComplete:(id)=>setState(()=>_floatingEmojis.removeWhere((e)=>e.id==id))),if(_showEmojiBar)Positioned(right:16,bottom:68,child:QuickEmojiBar(onTrigger:_triggerSticker)),if(_showStickerWheel)Positioned(right:0,bottom:85,child:RadialQuickStickerWheel(onTrigger:_triggerSticker,onClose:()=>setState(()=>_showStickerWheel=false))),
          ..._hearts.map((h) => TweenAnimationBuilder<double>(
            key: ValueKey(h['id']),
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 1050),
            builder: (_, val, child) => Positioned(
              right: h['right'] as double,
              bottom: 70 + val * 260,
              child: Opacity(opacity: (1 - val).clamp(0.0, 1.0), child: Transform.scale(scale: 0.7 + val * 0.6, child: child)),
            ),
            child: Icon(Icons.favorite, color: h['color'] as Color, size: 30),
          )),
          SafeArea(child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 8, 4),
              child: Row(children: [
                const CircleAvatar(radius: 17, backgroundColor: Color(0xFF111111), child: Text('AB', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 11, fontWeight: FontWeight.bold))),
                const SizedBox(width: 8),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    if (_lkConnected) Container(margin: const EdgeInsets.only(left: 6), padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: const Color(0xFF00C853), borderRadius: BorderRadius.circular(4)), child: const Text('ОНЛАЙН', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))),
                  ]),
                  Text('♥ $_likes', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                ]),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.flip_camera_ios_outlined, color: Colors.white, size: 20),
                  onPressed: () async {
                    if (_lkConnected && _lkRoom?.localParticipant != null) {
                      final pub = _lkRoom!.localParticipant!.videoTrackPublications.firstOrNull;
                      final track = pub?.track;
                      if (track is LocalVideoTrack) {
                        final nextPos = _lensIndex == 1 ? CameraPosition.back : CameraPosition.front;
                        await track.setCameraPosition(nextPos);
                        setState(() => _lensIndex = _lensIndex == 1 ? 0 : 1);
                      }
                    } else {
                      setState(() => _lensIndex = _lensIndex == 1 ? 0 : 1);
                    }
                  },
                ),
                IconButton(icon: const Icon(Icons.close, color: Colors.white, size: 22), onPressed: widget.onClose),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(children: [_pill('🔥 Ежедневный рейтинг'), const Spacer(), _pill('Галерея  $_galleryCount/14'), const SizedBox(width: 6), _pill('Путь к милли...')]),
            ),
            if (_isPkBattle) ...[
              const SizedBox(height: 6),
              SizedBox(height: 22, child: Row(children: [
                Expanded(flex: (ratio * 100).round(), child: Container(color: const Color(0xFFFE2C55), padding: const EdgeInsets.only(left: 10), alignment: Alignment.centerLeft, child: Text('$_leftScore', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)))),
                Expanded(flex: ((1 - ratio) * 100).round(), child: Container(color: const Color(0xFF1E88E5), padding: const EdgeInsets.only(right: 10), alignment: Alignment.centerRight, child: Text('$_rightScore', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)))),
              ])),
              SizedBox(height: 230, child: Row(children: [
                Expanded(child: _buildHostVideo()),
                Expanded(child: Container(color: const Color(0xFF4A148C), child: const Center(child: Text('RAFA... +', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))))),
              ])),
              GestureDetector(
                onTap: () => setState(() => _x3Active = !_x3Active),
                child: Container(margin: const EdgeInsets.only(top: 6), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: const Color(0xFF4A1525), borderRadius: BorderRadius.circular(14)), child: Text(_x3Active ? 'x3 подарочных очков  |  17 с.' : 'Обычный режим (x1)', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
              ),
            ],
            const Spacer(),
            if (_activeGiftBanner != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFE2C55), Color(0xFFFF8F00)]), borderRadius: BorderRadius.circular(20)),
                  child: Text(_activeGiftBanner!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            SizedBox(
              height: 155,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _chat.length,
                itemBuilder: (_, i) {
                  final m = _chat[i];
                  if (m['join'] == true) {
                    return Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14)), child: Text('👋  ${m['user']} ${m['text']}', style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)));
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      CircleAvatar(radius: 13, backgroundColor: m['c'] as Color, child: Text((m['user'] as String).toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
                      const SizedBox(width: 8),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m['user'], style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)), Text(m['text'], style: const TextStyle(color: Colors.white, fontSize: 13))])),
                    ]),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
              child: Row(children: [
Expanded(child: Container(height: 38, padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)), child: TextField(controller: _msgCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), onSubmitted: (txt) { if (txt.trim().isNotEmpty) { final msg = txt.trim(); setState(() => _chat.add({'user': widget.hostName, 'text': msg, 'join': false, 'c': const Color(0xFF111111)})); CloudService.sendLiveMessage(widget.hostName, msg); _msgCtrl.clear(); } }, decoration: const InputDecoration(hintText: 'Введите сообщение... 😊', hintStyle: TextStyle(color: Colors.white60, fontSize: 13), border: InputBorder.none)))),
const SizedBox(width: 6),
GestureDetector(onTap:()=>setState((){_showStickerWheel=!_showStickerWheel;_showEmojiBar=false;}),child:const CircleAvatar(radius:18,backgroundColor:Colors.black54,child:Icon(Icons.face_retouching_natural_rounded,color:Colors.white,size:19))),const SizedBox(width:6),GestureDetector(onTap:_openDjMusicDeck,child:const CircleAvatar(radius:18,backgroundColor:Colors.black54,child:Icon(Icons.music_note_rounded,color:Colors.white,size:19))),const SizedBox(width:6),GestureDetector(onTap:_openGifts,child:const CircleAvatar(radius:18,backgroundColor:Color(0xFFFF2C55),child:Icon(Icons.card_giftcard_rounded,color:Colors.white,size:19))),const SizedBox(width:6),GestureDetector(onTap:_openShareSheet,child:CircleAvatar(radius:18,backgroundColor:Colors.black54,child:Text('$_shares',style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold)))),
]),
),
])),
]),
),
);
}

  void _triggerSticker(StickerDef st, String? cp) { final r=Random(); setState(()=>_floatingEmojis.add(FloatingEmojiItem(id:++_emojiSeq,sticker:st,customFilePath:cp,startX:0.25+r.nextDouble()*0.5,drift:16,size:86))); }
  Future<void> _pickAndAddTrack(StateSetter? setModal) async {
    final picked = await ImagePicker().pickMedia();
    if (picked == null) return;
    if (!_myTracks.any((t) => t['path'] == picked.path)) {
      _myTracks.add({'name': picked.name, 'path': picked.path});
    }
    await _playTrack(picked.name, picked.path, setModal);
  }

  Future<void> _playTrack(String name, String path, StateSetter? setModal) async {
    try {
      await _player?.dispose();
      final next = VideoPlayerController.file(File(path));
      await next.initialize();
      await next.setLooping(true);
      await next.setVolume(_musicVolume);
      await next.play();
      _player = next;
      if (mounted) {
        setState(() {
          _currentTrackName = name;
          _currentTrackPath = path;
          _isPlayingMusic = true;
        });
      }
      if (setModal != null) setModal(() {});
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Не удалось запустить трек')));
      }
    }
  }

  Future<void> _togglePause(StateSetter? setModal) async {
    final p = _player;
    if (p == null) return;
    if (_isPlayingMusic) {
      await p.pause();
      if (mounted) setState(() => _isPlayingMusic = false);
    } else {
      await p.play();
      if (mounted) setState(() => _isPlayingMusic = true);
    }
    if (setModal != null) setModal(() {});
  }

  void _openDjMusicDeck() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141620),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.all(18),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              const Icon(Icons.library_music_rounded, color: Color(0xFF00F0FF), size: 22),
              const SizedBox(width: 8),
              const Text('DJ-пульт • Моя музыка', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
              const Spacer(),
              if (_currentTrackName != null)
                IconButton(
                  icon: Icon(_isPlayingMusic ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded, color: const Color(0xFFFF2466), size: 30),
                  onPressed: () => _togglePause(setModal),
                ),
            ]),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: const Color(0xFF1A1D2B), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.white10)),
              child: Row(children: [
                Icon(_musicVolume == 0 ? Icons.volume_off_rounded : Icons.volume_down_rounded, color: const Color(0xFF00F0FF), size: 20),
                Expanded(
                  child: Slider(
                    value: _musicVolume,
                    min: 0.0,
                    max: 1.0,
                    activeColor: const Color(0xFF00F0FF),
                    inactiveColor: Colors.white24,
                    onChanged: (v) async {
                      setModal(() => _musicVolume = v);
                      setState(() => _musicVolume = v);
                      await _player?.setVolume(v);
                    },
                  ),
                ),
Text('${(_musicVolume * 100).round()}%', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
]),
),
const SizedBox(height: 10),
SizedBox(
width: double.infinity,
height: 46,
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F0FF), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
onPressed: () => _pickAndAddTrack(setModal),
icon: const Icon(Icons.upload_file_rounded, size: 20),
label: const Text('+ Загрузить музыку / трек с телефона', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5)),
),
),
const SizedBox(height: 12),
if (_myTracks.isEmpty)
const Padding(
padding: EdgeInsets.symmetric(vertical: 14),
child: Text('Нажмите кнопку выше, чтобы загрузить свою музыку с телефона.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white54, fontSize: 12.5)),
)
else
ConstrainedBox(
constraints: const BoxConstraints(maxHeight: 200),
child: ListView.builder(
shrinkWrap: true,
itemCount: _myTracks.length,
itemBuilder: (c, i) {
final t = _myTracks[i];
final isCurrent = _currentTrackPath == t['path'];
return Container(
margin: const EdgeInsets.only(bottom: 8),
decoration: BoxDecoration(color: isCurrent ? const Color(0xFF1D2436) : const Color(0xFF1A1D2B), borderRadius: BorderRadius.circular(12), border: Border.all(color: isCurrent ? const Color(0xFF00F0FF) : Colors.white10)),
child: ListTile(
dense: true,
leading: Icon(isCurrent && _isPlayingMusic ? Icons.equalizer_rounded : Icons.music_note_rounded, color: isCurrent ? const Color(0xFF00F0FF) : Colors.white70),
title: Text(t['name']!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: isCurrent ? const Color(0xFF00F0FF) : Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
trailing: Row(mainAxisSize: MainAxisSize.min, children: [
IconButton(icon: Icon(isCurrent && _isPlayingMusic ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white), onPressed: () => isCurrent ? _togglePause(setModal) : _playTrack(t['name']!, t['path']!, setModal)),
IconButton(
icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF2466), size: 19),
onPressed: () async {
if (isCurrent) {
await _player?.dispose();
_player = null;
setState(() {
_currentTrackName = null;
_currentTrackPath = null;
_isPlayingMusic = false;
});
}
_myTracks.removeAt(i);
setModal(() {});
},
),
]),
),
);
},
),
),
]),
),
),
);
}
void _openShareSheet() {
final friends = [
{'name': 'Шахноза', 'nick': '@shaxhnoza_live', 'status': 'Подписчик • В сети', 'c': const Color(0xFF00796B)},
{'name': 'Болексын', 'nick': '@boleksyn_pro', 'status': 'Друг • В сети', 'c': const Color(0xFF2E7D32)},
{'name': 'Айгерим', 'nick': '@aigerim_vip', 'status': 'Подписчик', 'c': const Color(0xFF880E4F)},
{'name': 'Makosya', 'nick': '@makosya_kz', 'status': 'Друг • В сети', 'c': const Color(0xFF1565C0)},
{'name': 'Диана', 'nick': '@diana_kz', 'status': 'Подписчик', 'c': const Color(0xFF4A148C)},
{'name': 'Наргиз', 'nick': '@nargiz_star', 'status': 'Друг', 'c': const Color(0xFFD84315)},
];
final List sentTo = [];
showModalBottomSheet(
context: context,
backgroundColor: const Color(0xFF141620),
shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
builder: (ctx) => StatefulBuilder(
builder: (ctx, setModal) => Padding(
padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
child: Column(mainAxisSize: MainAxisSize.min, children: [
Row(children: [
const Icon(Icons.reply_rounded, color: Color(0xFF00F0FF), size: 22),
const SizedBox(width: 8),
const Text('Поделиться эфиром', style: TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w900)),
const Spacer(),
IconButton(icon: const Icon(Icons.close_rounded, color: Colors.white54), onPressed: () => Navigator.pop(ctx)),
]),
const Align(alignment: Alignment.centerLeft, child: Text('Друзья и подписчики Stream Live:', style: TextStyle(color: Colors.white54, fontSize: 12))),
const SizedBox(height: 10),
ConstrainedBox(
constraints: const BoxConstraints(maxHeight: 260),
child: ListView.builder(
shrinkWrap: true,
itemCount: friends.length,
itemBuilder: (c, i) {
final f = friends[i];
final nick = f['nick'] as String;
final isSent = sentTo.contains(nick);
final name = f['name'] as String;
return ListTile(
contentPadding: const EdgeInsets.symmetric(horizontal: 4),
leading: CircleAvatar(radius: 20, backgroundColor: f['c'] as Color, child: Text(name.substring(0, 2).toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))),
title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5)),
subtitle: Text('${f['status']} • $nick', style: const TextStyle(color: Colors.white54, fontSize: 11)),
trailing: SizedBox(
height: 32,
child: ElevatedButton(
style: ElevatedButton.styleFrom(backgroundColor: isSent ? Colors.white12 : const Color(0xFFFF2466), foregroundColor: isSent ? Colors.white60 : Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
onPressed: isSent
? null
: () {
setModal(() => sentTo.add(nick));
setState(() {
_shares++;
_chat.add({'user': UserSession.displayName, 'lvl': 'VIP', 'text': 'пригласил(-а) в эфир $name ($nick)', 'isHost': false, 'system': true});
});
},
child: Text(isSent ? 'Отправлено ✓' : 'Отправить', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
),
),
);
},
),
),
]),
),
),
);
}

  @override
  Widget build(BuildContext context) {
    final total = (_leftScore + _rightScore).clamp(1, 9999999);
    final ratio = (_leftScore / total).clamp(0.15, 0.85);
    return Scaffold(
      backgroundColor: Colors.black,
      body: GestureDetector(
        onTap: _spawnHeart,
        child: Stack(fit: StackFit.expand, children: [
          if (!_isPkBattle) _buildHostVideo(),LiveReactionsLayer(items:_floatingEmojis,onComplete:(id)=>setState(()=>_floatingEmojis.removeWhere((e)=>e.id==id))),if(_showEmojiBar)Positioned(right:16,bottom:68,child:QuickEmojiBar(onTrigger:_triggerSticker)),if(_showStickerWheel)Positioned(right:0,bottom:85,child:RadialQuickStickerWheel(onTrigger:_triggerSticker,onClose:()=>setState(()=>_showStickerWheel=false))),
          ..._hearts.map((h) => TweenAnimationBuilder<double>(
            key: ValueKey(h['id']),
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 1050),
            builder: (_, val, child) => Positioned(
              right: h['right'] as double,
              bottom: 70 + val * 260,
              child: Opacity(opacity: (1 - val).clamp(0.0, 1.0), child: Transform.scale(scale: 0.7 + val * 0.6, child: child)),
            ),
            child: Icon(Icons.favorite, color: h['color'] as Color, size: 30),
          )),
          SafeArea(child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 8, 4),
              child: Row(children: [
                const CircleAvatar(radius: 17, backgroundColor: Color(0xFF111111), child: Text('AB', style: TextStyle(color: Color(0xFFD4AF37), fontSize: 11, fontWeight: FontWeight.bold))),
                const SizedBox(width: 8),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    if (_lkConnected) Container(margin: const EdgeInsets.only(left: 6), padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1), decoration: BoxDecoration(color: const Color(0xFF00C853), borderRadius: BorderRadius.circular(4)), child: const Text('ОНЛАЙН', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold))),
                  ]),
                  Text('♥ $_likes', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                ]),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.flip_camera_ios_outlined, color: Colors.white, size: 20),
                  onPressed: () async {
                    if (_lkConnected && _lkRoom?.localParticipant != null) {
                      final pub = _lkRoom!.localParticipant!.videoTrackPublications.firstOrNull;
                      final track = pub?.track;
                      if (track is LocalVideoTrack) {
                        final nextPos = _lensIndex == 1 ? CameraPosition.back : CameraPosition.front;
                        await track.setCameraPosition(nextPos);
                        setState(() => _lensIndex = _lensIndex == 1 ? 0 : 1);
                      }
                    } else {
                      setState(() => _lensIndex = _lensIndex == 1 ? 0 : 1);
                    }
                  },
                ),
                IconButton(icon: const Icon(Icons.close, color: Colors.white, size: 22), onPressed: widget.onClose),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(children: [_pill('🔥 Ежедневный рейтинг'), const Spacer(), _pill('Галерея  $_galleryCount/14'), const SizedBox(width: 6), _pill('Путь к милли...')]),
            ),
            if (_isPkBattle) ...[
              const SizedBox(height: 6),
              SizedBox(height: 22, child: Row(children: [
                Expanded(flex: (ratio * 100).round(), child: Container(color: const Color(0xFFFE2C55), padding: const EdgeInsets.only(left: 10), alignment: Alignment.centerLeft, child: Text('$_leftScore', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)))),
                Expanded(flex: ((1 - ratio) * 100).round(), child: Container(color: const Color(0xFF1E88E5), padding: const EdgeInsets.only(right: 10), alignment: Alignment.centerRight, child: Text('$_rightScore', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12)))),
              ])),
              SizedBox(height: 230, child: Row(children: [
                Expanded(child: _buildHostVideo()),
                Expanded(child: Container(color: const Color(0xFF4A148C), child: const Center(child: Text('RAFA... +', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))))),
              ])),
              GestureDetector(
                onTap: () => setState(() => _x3Active = !_x3Active),
                child: Container(margin: const EdgeInsets.only(top: 6), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: const Color(0xFF4A1525), borderRadius: BorderRadius.circular(14)), child: Text(_x3Active ? 'x3 подарочных очков  |  17 с.' : 'Обычный режим (x1)', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
              ),
            ],
            const Spacer(),
            if (_activeGiftBanner != null)
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFE2C55), Color(0xFFFF8F00)]), borderRadius: BorderRadius.circular(20)),
                  child: Text(_activeGiftBanner!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
            SizedBox(
              height: 155,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _chat.length,
                itemBuilder: (_, i) {
                  final m = _chat[i];
                  if (m['join'] == true) {
                    return Container(margin: const EdgeInsets.only(bottom: 6), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(14)), child: Text('👋  ${m['user']} ${m['text']}', style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600)));
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      CircleAvatar(radius: 13, backgroundColor: m['c'] as Color, child: Text((m['user'] as String).toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold))),
                      const SizedBox(width: 8),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m['user'], style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)), Text(m['text'], style: const TextStyle(color: Colors.white, fontSize: 13))])),
                    ]),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
              child: Row(children: [
Expanded(child: Container(height: 38, padding: const EdgeInsets.symmetric(horizontal: 12), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)), child: TextField(controller: _msgCtrl, style: const TextStyle(color: Colors.white, fontSize: 13), onSubmitted: (txt) { if (txt.trim().isNotEmpty) { final msg = txt.trim(); setState(() => _chat.add({'user': widget.hostName, 'text': msg, 'join': false, 'c': const Color(0xFF111111)})); CloudService.sendLiveMessage(widget.hostName, msg); _msgCtrl.clear(); } }, decoration: const InputDecoration(hintText: 'Введите сообщение... 😊', hintStyle: TextStyle(color: Colors.white60, fontSize: 13), border: InputBorder.none)))),
const SizedBox(width: 6),
GestureDetector(onTap:()=>setState((){_showStickerWheel=!_showStickerWheel;_showEmojiBar=false;}),child:const CircleAvatar(radius:18,backgroundColor:Colors.black54,child:Icon(Icons.face_retouching_natural_rounded,color:Colors.white,size:19))),const SizedBox(width:6),GestureDetector(onTap:_openDjMusicDeck,child:const CircleAvatar(radius:18,backgroundColor:Colors.black54,child:Icon(Icons.music_note_rounded,color:Colors.white,size:19))),const SizedBox(width:6),GestureDetector(onTap:_openGifts,child:const CircleAvatar(radius:18,backgroundColor:Color(0xFFFF2C55),child:Icon(Icons.card_giftcard_rounded,color:Colors.white,size:19))),const SizedBox(width:6),GestureDetector(onTap:_openShareSheet,child:const CircleAvatar(radius:18,backgroundColor:Colors.black54,child:Icon(Icons.reply,color:Colors.white,size:19))),
                ]),
),
])),
]),
),
);
}
}