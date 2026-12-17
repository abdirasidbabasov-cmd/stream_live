import 'dart:async';
import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'cloud_service.dart';
import 'dart:math';
import 'package:flutter/services.dart';
import 'livekit_service.dart';
import 'live_reactions.dart';

class LiveViewerScreen extends StatefulWidget {
  final VoidCallback onClose;
  const LiveViewerScreen({super.key, required this.onClose});

  @override
  State<LiveViewerScreen> createState() => _LiveViewerScreenState();
}

class _LiveViewerScreenState extends State<LiveViewerScreen> {
  Room? _room;
  List<Map<String, dynamic>> _streams = [];
  List<Map<String, dynamic>> _chat = [];
  bool _loading = true;
  String _viewerName = 'Гость_${DateTime.now().second}';
  final _msgCtrl = TextEditingController();
  StreamSubscription? _chatSub;
  bool _showStickerWheel = false;
  bool _showEmojiBar = false;
  int _emojiSeq = 0;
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
      builder: (ctx) => LiveReactionsLayer(items: _floatingEmojis, onComplete: (id) => setState(() => _floatingEmojis.removeWhere((e) => e.id == id))),
            if (_showEmojiBar) Positioned(right: 16, bottom: 68, child: QuickEmojiBar(onTrigger: _triggerSticker)),
            if (_showStickerWheel) Positioned(right: 0, bottom: 85, child: RadialQuickStickerWheel(onTrigger: _triggerSticker, onClose: () => setState(() => _showStickerWheel = false))),
            SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.music_note_rounded, color: Colors.cyan),
              title: const Text('Deep Night Bass', style: TextStyle(color: Colors.white)),
              onTap: () { Navigator.pop(ctx); CloudService.sendLiveMessage(_viewerName, '\u{1F3B5} Deep Night Bass'); },
            ),
            ListTile(
              leading: const Icon(Icons.music_note_rounded, color: Colors.cyan),
              title: const Text('Almaty Sunset', style: TextStyle(color: Colors.white)),
              onTap: () { Navigator.pop(ctx); CloudService.sendLiveMessage(_viewerName, '\u{1F3B5} Almaty Sunset'); },
            ),
          ],
        ),
      ),
    );
  }

  void _openGiftsSheet() {
    final gifts = [
      ['\u{1F339}', 'Rose', 10],
      ['\u{1F496}', 'Heart', 50],
      ['\u{1F525}', 'Fire', 100],
      ['\u{1F451}', 'Crown', 500],
      ['\u{1F48E}', 'Diamond', 1000],
      ['\u{1F3CE}', 'Car', 5000],
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141824),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: gifts.map((g) => GestureDetector(
              onTap: () {
                Navigator.pop(ctx);
                CloudService.sendLiveMessage(_viewerName, '\u{1F381} \${g[1]} \${g[0]} (+\${g[2]})');
                _triggerSticker(StickerDef(id: 'g', emoji: g[0] as String), null);
              },
              child: Chip(label: Text('\${g[0]} \${g[1]} (\${g[2]})')),
            )).toList(),
          ),
        ),
      ),
    );
  }

  void _openShareSheet() {
    setState(() => _shares++);
    Clipboard.setData(const ClipboardData(text: 'https://streamlive.app'));
    CloudService.sendLiveMessage(_viewerName, '\u{1F517} \u{043F}\u{043E}\u{0434}\u{0435}\u{043B}\u{0438}\u{043B}\u{0441}\u{044F} \u{044D}\u{0444}\u{0438}\u{0440}\u{043E}\u{043C}');
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('\u{0421}\u{0441}\u{044B}\u{043B}\u{043A}\u{0430} \u{0441}\u{043A}\u{043E}\u{043F}\u{0438}\u{0440}\u{043E}\u{0432}\u{0430}\u{043D}\u{0430}')));
  }

  @override
  void initState() {
    super.initState();
    _initViewer();
  }

  Future<void> _initViewer() async {
    final list = await CloudService.fetchActiveStreams();
    if (!mounted) return;
    setState(() {
      _streams = list;
      _loading = false;
    });
    if (list.isNotEmpty) {
      await _joinRoom(list.first['room_name'] ?? 'ab_main_live');
    }
    _chatSub = CloudService.liveChatStream().listen((msgs) {
      if (mounted) setState(() => _chat = msgs);
    });
  }

  Future<void> _joinRoom(String roomName) async {
    await _room?.disconnect();
    await _room?.dispose();
    final room = await LiveKitService.connectRoom(
      roomName: roomName,
      userName: _viewerName,
      isHost: false,
    );
    room.addListener(() {
      if (mounted) setState(() {});
    });
    if (mounted) setState(() => _room = room);
  }

  @override
  void dispose() {
    _chatSub?.cancel();
    _msgCtrl.dispose();
    _room?.disconnect();
    _room?.dispose();
    super.dispose();
  }

  Widget _buildRemoteVideo() {
    if (_room != null) {
      for (final p in _room!.remoteParticipants.values) {
        final pub = p.videoTrackPublications.firstOrNull;
        final track = pub?.track;
        if (track != null) {
          return VideoTrackRenderer(track, fit: VideoViewFit.cover);
        }
      }
    }
    return Container(
      color: const Color(0xFF1A1A1E),
      child: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(color: Color(0xFFFE2C55)),
          const SizedBox(height: 14),
          Text(
            _streams.isEmpty
                ? 'Сейчас нет активных эфиров.\nЗапустите эфир на 1-м телефоне!'
                : 'Подключаемся к видеопотоку ${_streams.first['host_name']}...',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFE2C55)),
            onPressed: _initViewer,
            child: const Text('Обновить список эфиров', style: TextStyle(color: Colors.white)),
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
                      controller: _msgCtrl,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      onSubmitted: (txt) {
                        if (txt.trim().isNotEmpty) {
                          CloudService.sendLiveMessage(_viewerName, txt.trim());
                          _msgCtrl.clear();
                        }
                      },
                      decoration: const InputDecoration(hintText: 'Написать в эфир...', hintStyle: TextStyle(color: Colors.white60, fontSize: 13), border: InputBorder.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => CloudService.sendLiveMessage(_viewerName, 'отправил(-а) Розу 🌹 (+100)', isGift: true),
                  child: const CircleAvatar(radius: 19, backgroundColor: Color(0xFFFE2C55), child: Text('🌹', style: TextStyle(fontSize: 18))),
                ),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}
