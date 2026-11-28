import 'dart:async';
import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'cloud_service.dart';
import 'livekit_service.dart';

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
