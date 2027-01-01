import 'live_gifts.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'cloud_service.dart';
import 'dart:math';
import 'package:flutter/services.dart';
import 'livekit_service.dart';
import 'live_reactions.dart';
import 'live_gifts.dart';

class LiveViewerScreen extends StatefulWidget {
  final VoidCallback onClose;
  const LiveViewerScreen({super.key, required this.onClose});

  @override
  State<LiveViewerScreen> createState() => _LiveViewerScreenState();
}

class _LiveViewerScreenState extends State<LiveViewerScreen> {
  Room? _room;
  EventsListener<RoomEvent>? _lkListener;
  String _lkStatus = 'Подключение...';
  List<Map<String, dynamic>> _streams = [];
  List<Map<String, dynamic>> _chat = [];
  bool _loading = true;
  String _viewerName = 'Гость_${DateTime.now().second}';
  
  StreamSubscription? _chatSub;
  bool _showStickerWheel = false;
  bool _showEmojiBar = false;
  int _emojiSeq = 0;
  ActiveGiftAnimation? _activeFullGift;
  final Set<String> _seenNetGifts = {};
  int _shares = 13;
  final List<FloatingEmojiItem> _floatingEmojis = [];

  void _triggerSticker(StickerDef st, String? customPath) {
    final rnd = Random();
    setState(() {
      _floatingEmojis.add(FloatingEmojiItem(
        id: ++_emojiSeq,
        sticker: st,
        customFilePath: customPath,
        startX: 0.25 + rnd.nextDouble() * 0.5,
        drift: 14 + rnd.nextDouble() * 20,
        size: 86,
      ));
    });
  }

  void _openMusicSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141824),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.music_note_rounded, color: Colors.cyan),
              title: const Text('Deep Night Bass', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                CloudService.sendLiveMessage(_viewerName, '\u{1F3B5} Deep Night Bass');
              },
            ),
            ListTile(
              leading: const Icon(Icons.music_note_rounded, color: Colors.cyan),
              title: const Text('Almaty Sunset', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                CloudService.sendLiveMessage(_viewerName, '\u{1F3B5} Almaty Sunset');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openGiftsSheet() {
    showEnhancedGiftsSheet(
      context: context,
      targetLabel: 'Ведущий эфира',
      initialBalance: 1000,
      onSendGift: (g, combo) {
        final msgText = "отправил(-а) ${g.emoji} ${g.name} x$combo (+${g.cost})";
        LiveKitService.sendRoomEvent(_room, {'type': 'gift', 'user': _viewerName, 'giftId': g.id, 'text': msgText, 'combo': combo});
        setState(() {
          _chat.add({'user': _viewerName, 'text': msgText, 'isGift': true});
          _activeFullGift = ActiveGiftAnimation(
            id: DateTime.now().millisecondsSinceEpoch,
            sender: _viewerName,
            target: 'Ведущий эфира',
            gift: g,
            combo: combo,
          );
        });
        return true;
      },
    );
  }

  Future<void> _initViewer() async {
    _chatSub?.cancel();
    _chatSub = CloudService.liveChatStream().listen((msgs) {
      if (mounted) {
        final ng = tryBuildNetworkGift(msgs, _viewerName, _seenNetGifts);
        setState(() {
          _chat = msgs;
          if (ng != null) _activeFullGift = ng;
        });
      }
    });
    final list = await CloudService.fetchActiveStreams();
    if (!mounted) return;
    setState(() {
      _streams = list;
      _loading = false;
    });
    if (list.isNotEmpty) {
      await _joinRoom(list.first['room_name'] ?? 'ab_main_live');
    } else {
      await _joinRoom('ab_main_live');
    }
    _chatSub = CloudService.liveChatStream().listen((msgs) {
      if (mounted) { final ng = tryBuildNetworkGift(msgs, _viewerName, _seenNetGifts); setState(() { _chat = msgs; if (ng != null) _activeFullGift = ng; }); }
    });
  }

  Future<void> _joinRoom(String roomName) async {
    await _room?.disconnect();
    await _room?.dispose();
    final room = await LiveKitService.connectRoom(
      roomName: roomName,
      userName: "\${_viewerName}_viewer_\${DateTime.now().millisecondsSinceEpoch % 9999}",
      isHost: false,
    );
    _lkListener?.dispose();
    _lkListener = LiveKitService.listenRoomEvents(room, (data) {
      if (!mounted) return;
      final type = data['type'];
      if (type == 'chat') {
        setState(() => _chat.add({'user': data['user'] ?? 'Гость', 'text': data['text'] ?? ''}));
      } else if (type == 'gift') {
        final gid = data['giftId'];
        final sender = (data['user'] ?? 'Зритель').toString();
        final text = (data['text'] ?? 'отправил(-а) подарок').toString();
        final combo = (data['combo'] is int) ? data['combo'] as int : 1;
        final gift = kAllLiveGifts.firstWhere((g) => g.id == gid, orElse: () => kAllLiveGifts.first);
        setState(() {
          _chat.add({'user': sender, 'text': text, 'isGift': true});
          _activeFullGift = ActiveGiftAnimation(id: DateTime.now().millisecondsSinceEpoch, sender: sender, target: 'Ведущий', gift: gift, combo: combo);
        });
      }
    });
    room.addListener(() {
      if (mounted) setState(() => _lkStatus = "В эфире (участников: \${room.remoteParticipants.length + 1})");
    });
    if (mounted) setState(() { _room = room; _lkStatus = "Подключено (участников: \${room.remoteParticipants.length + 1})"; });
  }

  @override
  void dispose() {
    _chatSub?.cancel();
    
    _room?.disconnect();
    _room?.dispose();
    super.dispose();
  }

  Widget _buildRemoteVideo() {
    if (_room != null) {
      for (final p in _room!.remoteParticipants.values) {
        for (final pub in p.videoTrackPublications) {
          if (pub.track is VideoTrack) {
            return VideoTrackRenderer(pub.track as VideoTrack, fit: VideoViewFit.cover);
          }
        }
      }
    }
    return Container(
      color: const Color(0xFF1A1A1E),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(color: Color(0xFFFF2C55)),
          const SizedBox(height: 14),
          Text("Ожидание видеопотока ведущего...\n\$_lkStatus", textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF2C55)),
            onPressed: _initViewer,
            child: const Text('Переподключиться к эфиру', style: TextStyle(color: Colors.white)),
          ),
        ]),
      ),
    );
  }

  void _renameViewer() {
    final c = TextEditingController(text: _viewerName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ваше имя в чате'),
        content: TextField(controller: c, autofocus: true),
        actions: [
          ElevatedButton(
            onPressed: () {
              if (c.text.trim().isNotEmpty) setState(() => _viewerName = c.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localMsgCtrl = TextEditingController();
    final active = _streams.isNotEmpty ? _streams.first : null;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(fit: StackFit.expand, children: [
        if (!_loading) _buildRemoteVideo(),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
              child: Row(children: [
                const CircleAvatar(radius: 17, backgroundColor: Color(0xFFFE2C55), child: Icon(Icons.live_tv, color: Colors.white, size: 18)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(active?['host_name'] ?? 'Прямой эфир', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(active?['title'] ?? 'Ожидание стрима...', style: const TextStyle(color: Colors.white70, fontSize: 11)),
                  ]),
                ),
                TextButton(
                  onPressed: _renameViewer,
                  child: Text('Имя: $_viewerName', style: const TextStyle(color: Colors.amber, fontSize: 11)),
                ),
                IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: widget.onClose),
              ]),
            ),
            const Spacer(),
            SizedBox(
              height: 160,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _chat.length,
                itemBuilder: (_, i) {
                  final m = _chat[i];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '${m['user']}: ${m['text']}',
                      style: TextStyle(color: m['join'] == true ? Colors.amber : Colors.white, fontSize: 13, fontWeight: m['join'] == true ? FontWeight.bold : FontWeight.normal),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Row(children: [
                Expanded(
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                    child: TextField(
                      controller: localMsgCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      onSubmitted: (txt) {
                        if (txt.trim().isNotEmpty) {
                          CloudService.sendLiveMessage(_viewerName, txt.trim());
                          localMsgCtrl.clear();
                        }
                      },
                      decoration: const InputDecoration(hintText: 'Написать в эфир...', hintStyle: TextStyle(color: Colors.white60, fontSize: 13), border: InputBorder.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  final txt = localMsgCtrl.text.trim();
                  if (txt.isEmpty) return;
                  LiveKitService.sendRoomEvent(_room, {'type': 'chat', 'user': _viewerName, 'text': txt});
                  setState(() => _chat.add({'user': _viewerName, 'text': txt}));
                  localMsgCtrl.clear();
                },
                child: const CircleAvatar(radius: 18, backgroundColor: Color(0xFF00F2FE), child: Icon(Icons.send_rounded, color: Colors.black, size: 18)),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: _openGiftsSheet,
                child: const CircleAvatar(radius: 19, backgroundColor: Color(0xFFFF2C55), child: Text('🎁', style: TextStyle(fontSize: 18))),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => { LiveKitService.sendRoomEvent(_room, {'type': 'chat', 'user': _viewerName, 'text': '❤️ поставил(-а) лайк'}); setState(() => _chat.add({'user': _viewerName, 'text': '❤️ поставил(-а) лайк'})); },
                child: const CircleAvatar(radius: 18, backgroundColor: Colors.white12, child: Text('❤️', style: TextStyle(fontSize: 16))),
              ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}
