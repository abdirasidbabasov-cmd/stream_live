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
  void _triggerSticker(StickerDef st, String? cp) { final r=Random(); setState(()=>_floatingEmojis.add(FloatingEmojiItem(id:++_emojiSeq,sticker:st,customFilePath:cp,startX:0.25+r.nextDouble()*0.5,drift:16,size:86))); }
  void _openDjMusicDeck() { showModalBottomSheet(context:context,backgroundColor:const Color(0xFF141824),builder:(ctx)=>SafeArea(child:Column(mainAxisSize:MainAxisSize.min,children:[ListTile(leading:const Icon(Icons.music_note,color:Colors.cyan),title:const Text('Deep Night Bass',style:TextStyle(color:Colors.white)),onTap:(){Navigator.pop(ctx);CloudService.sendLiveMessage(widget.hostName,'\u{1F3B5} Deep Night Bass');}),ListTile(leading:const Icon(Icons.music_note,color:Colors.cyan),title:const Text('Almaty Sunset',style:TextStyle(color:Colors.white)),onTap:(){Navigator.pop(ctx);CloudService.sendLiveMessage(widget.hostName,'\u{1F3B5} Almaty Sunset');})]))); }
  void _openShareSheet() { setState(()=>_shares++); Clipboard.setData(const ClipboardData(text:'https://streamlive.app')); CloudService.sendLiveMessage(widget.hostName,'\u{1F517} Share'); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Link copied'))); }

  int _leftScore = 3077, _rightScore = 4448, _galleryCount = 0, _likes = 2800, _lensIndex = 1;
  String? _activeGiftBanner;
  final List<Map<String, dynamic>> _hearts = [];
  final _msgCtrl = TextEditingController();
  final _rnd = Random();
  StreamSubscription? _chatSub;
  Room? _lkRoom;

  final List<Map<String, dynamic>> _chat = [
    {'user': 'shodiyorabsadikovs', 'text': 'privet krasavitsa', 'join': false, 'c': const Color(0xFF455A64)},
    {'user': 'Нурик 65', 'text': '😍❤️', 'join': false, 'c': const Color(0xFF6D4C41)},
  ];

  @override
  void initState() {
    super.initState();
    _startLiveKit();
    _chatSub = CloudService.liveChatStream().listen((cloudMsgs) {
      if (cloudMsgs.isNotEmpty && mounted) {
        setState(() {
          _chat.clear();
          _chat.addAll(cloudMsgs);
        });
      }
    });
  }

  Future<void> _startLiveKit() async {
    try {
      // Освобождаем локальный предпросмотр, чтобы LiveKit забрал камеру и микрофон
      const roomName = 'ab_main_live';
      final room = await LiveKitService.connectRoom(
        roomName: roomName,
        userName: widget.hostName,
        isHost: true,
      );
      await CloudService.startStreamRecord(widget.hostName, widget.title, roomName);
      if (mounted) {
        setState(() {
          _lkRoom = room;
          _lkConnected = true;
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _chatSub?.cancel();
    _msgCtrl.dispose();
    CloudService.stopStreamRecord(widget.hostName);
    _lkRoom?.disconnect();
    _lkRoom?.dispose();
    super.dispose();
  }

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
GestureDetector(onTap: () => setState(() => _isPkBattle = !_isPkBattle), child: CircleAvatar(radius: 18, backgroundColor: _isPkBattle ? Colors.amber : Colors.black54, child: Icon(Icons.flash_on, color: _isPkBattle ? Colors.black : Colors.white, size: 19))),
const SizedBox(width: 6),
GestureDetector(onTap: () => _sendGift('Роза 🌹', 50, 100), child: const CircleAvatar(radius: 18, backgroundColor: Colors.black54, child: Text('🌹', style: TextStyle(fontSize: 18)))),
const SizedBox(width: 6),
GestureDetector(onTap: _openGifts, child: const CircleAvatar(radius: 18, backgroundColor: Color(0xFFFE2C55), child: Icon(Icons.card_giftcard, color: Colors.white, size: 19))),
const SizedBox(width: 6),
GestureDetector(onTap:()=>setState((){_showEmojiBar=!_showEmojiBar;_showStickerWheel=false;}),child:const CircleAvatar(radius:18,backgroundColor:Colors.black54,child:Icon(Icons.emoji_emotions_outlined,color:Colors.white,size:19))),const SizedBox(width:6),GestureDetector(onTap:()=>setState((){_showStickerWheel=!_showStickerWheel;_showEmojiBar=false;}),child:const CircleAvatar(radius:18,backgroundColor:Colors.black54,child:Icon(Icons.face_retouching_natural_rounded,color:Colors.white,size:19))),const SizedBox(width:6),GestureDetector(onTap:_openDjMusicDeck,child:const CircleAvatar(radius:18,backgroundColor:Colors.black54,child:Icon(Icons.music_note_rounded,color:Colors.white,size:19))),const SizedBox(width:6),GestureDetector(onTap:_openShareSheet,child:CircleAvatar(radius:18,backgroundColor:Colors.black54,child:Text('\$_shares',style:const TextStyle(color:Colors.white,fontSize:11,fontWeight:FontWeight.bold)))),
]),
),
])),
]),
),
);
}
}