import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'auth_screen.dart';
import 'live_camera_view.dart';
import 'live_reactions.dart';
import 'platform_revenue.dart';

class VoiceLiveScreen extends StatefulWidget {
  final String title;
  final int bal;
  final Function(int cost) onSpend;
  final VoidCallback onClose;

  const VoiceLiveScreen({
    super.key,
    required this.title,
    required this.bal,
    required this.onSpend,
    required this.onClose,
  });

  @override
  State<VoiceLiveScreen> createState() => _VoiceLiveScreenState();
}

class _VoiceLiveScreenState extends State<VoiceLiveScreen> {
  bool _micMuted = false;
  bool _cameraOn = false;
  int _lensIndex = 1; // 1 = передняя, 0 = задняя
  bool _pulse = false;
  bool _isPlayingMusic = false;
  bool _showEmojiBar = false;
  double _musicVolume = 0.25;
  String? _currentTrackName;
  String? _currentTrackPath;
  VideoPlayerController? _player;
  final List<Map<String, String>> _myTracks = [];
  final List<FloatingEmojiItem> _floatingEmojis = [];
  int _emojiSeq = 0;

  int _viewers = 466;
  int _likes = 699;
  int _shares = 13;
  int _hostNeon = 1240;
  Timer? _pulseTimer;
  final _msgCtrl = TextEditingController();

  final List<Map<String, dynamic>?> _seats = [
    {
      'name': 'Шахноза',
      'neon': 67,
      'muted': false,
      'cam': true,
      'locked': false,
      'photo': 'https://unsplash.com',
      'c': const Color(0xFF00796B),
    },
    {
      'name': 'Болексын',
      'neon': 136,
      'muted': false,
      'cam': false,
      'locked': false,
      'photo': 'https://unsplash.com',
      'c': const Color(0xFF2E7D32),
    },
    {
      'name': 'Айгерим',
      'neon': 45,
      'muted': true,
      'cam': false,
      'locked': false,
      'photo': 'https://unsplash.com',
      'c': const Color(0xFF880E4F),
    },
    {
      'name': 'Makosya',
      'neon': 18,
      'muted': false,
      'cam': true,
      'locked': false,
      'photo': 'https://unsplash.com',
      'c': const Color(0xFF1565C0),
    },
    {
      'name': 'Диана',
      'neon': 24,
      'muted': false,
      'cam': false,
      'locked': false,
      'photo': 'https://unsplash.com',
      'c': const Color(0xFF4A148C),
    },
    {
      'name': 'Наргиз',
      'neon': 92,
      'muted': false,
      'cam': false,
      'locked': false,
      'photo': 'https://unsplash.com',
      'c': const Color(0xFFD84315),
    },
    null,
    {'name': 'Закрыто', 'neon': 0, 'muted': true, 'cam': false, 'locked': true, 'c': const Color(0xFF263238)},
  ];

  final List<Map<String, dynamic>> _chat = [
    {'user': 'Elvis_KZ', 'lvl': '12', 'text': 'Топовый голосовой эфир, всем салам 🔥', 'isHost': false},
    {'user': 'yaşarın kızı', 'lvl': '7', 'text': 'Включите свою музыку на фон 🎶', 'isHost': false},
    {'user': UserSession.displayName, 'lvl': 'VIP', 'text': 'Добро пожаловать в голосовой чат Stream Live!', 'isHost': true},
  ];

  @override
  void initState() {
    super.initState();
    _pulseTimer = Timer.periodic(const Duration(milliseconds: 700), (_) {
      if (mounted) setState(() => _pulse = !_pulse);
    });
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    _player?.dispose();
    if (_cameraOn) SharedLiveCamera.release();
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickHostAvatar() async {
    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (img != null) {
      await UserSession.setAvatar(img.path);
      if (mounted) setState(() {});
    }
  }

  void _toggleCamera() {
    setState(() {
      _cameraOn = !_cameraOn;
      if (!_cameraOn) {
        SharedLiveCamera.release();
      }
    });
  }

  void _switchLens() {
    setState(() {
      _cameraOn = true;
      _lensIndex = _lensIndex == 1 ? 0 : 1;
    });
  }

  void _openHostControls() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141620),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: Icon(_cameraOn ? Icons.videocam_off_rounded : Icons.videocam_rounded, color: const Color(0xFF00F0FF)),
            title: Text(_cameraOn ? 'Выключить мою камеру' : 'Включить мою камеру в слоте', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pop(ctx);
              _toggleCamera();
            },
          ),
          if (_cameraOn)
            ListTile(
              leading: const Icon(Icons.flip_camera_ios_rounded, color: Color(0xFF00F0FF)),
              title: Text('Переключить камеру (${_lensIndex == 1 ? 'на заднюю' : 'на переднюю'})', style: const TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                _switchLens();
              },
            ),
          ListTile(
            leading: Icon(_micMuted ? Icons.mic_rounded : Icons.mic_off_rounded, color: Colors.white),
            title: Text(_micMuted ? 'Включить микрофон' : 'Выключить микрофон', style: const TextStyle(color: Colors.white)),
            onTap: () {
              setState(() => _micMuted = !_micMuted);
              Navigator.pop(ctx);
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_circle_rounded, color: Colors.amber),
            title: const Text('Выбрать главное фото профиля', style: TextStyle(color: Colors.amber)),
            onTap: () {
              Navigator.pop(ctx);
              _pickHostAvatar();
            },
          ),
        ]),
      ),
    );
  }

  void _triggerSticker(QuickStickersStore.getQuickStickers().last) {
    final rnd = Random();
    setState(() {
      _floatingEmojis.add(FloatingEmojiItem(
        id: ++_emojiSeq,
        emoji: emoji,
        startX: 0.08 + rnd.nextDouble() * 0.28,
        drift: 14 + rnd.nextDouble() * 18,
        size: 26 + rnd.nextDouble() * 10,
      ));
      if (emoji == '❤️') _likes++;
    });
  }

  Future<void> _pickAndAddTrack(StateSetter? setModal) async {
    final picked = await ImagePicker().pickMedia();
    if (picked == null) return;
    final name = picked.name;
    final path = picked.path;
    if (!_myTracks.any((t) => t['path'] == path)) {
      _myTracks.add({'name': name, 'path': path});
    }
    await _playTrack(name, path, setModal);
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось запустить выбранный трек')),
        );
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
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
const SizedBox(height: 14),
if (_myTracks.isEmpty)
const Padding(
padding: EdgeInsets.symmetric(vertical: 16),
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
decoration: BoxDecoration(
color: isCurrent ? const Color(0xFF1D2436) : const Color(0xFF1A1D2B),
borderRadius: BorderRadius.circular(12),
border: Border.all(color: isCurrent ? const Color(0xFF00F0FF) : Colors.white10),
),
child: ListTile(
dense: true,
leading: Icon(isCurrent && _isPlayingMusic ? Icons.equalizer_rounded : Icons.music_note_rounded, color: isCurrent ? const Color(0xFF00F0FF) : Colors.white70),
title: Text(t['name']!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: isCurrent ? const Color(0xFF00F0FF) : Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
trailing: Row(mainAxisSize: MainAxisSize.min, children: [
IconButton(
icon: Icon(isCurrent && _isPlayingMusic ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white),
onPressed: () => isCurrent ? _togglePause(setModal) : _playTrack(t['name']!, t['path']!, setModal),
),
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
],
),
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
    final sentTo = <String>{};

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141620),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                const Icon(Icons.reply_rounded, color: Color(0xFF00F0FF), size: 22),
                const SizedBox(width: 8),
                const Text('Поделиться эфиром', style: TextStyle(color: Colors.white, fontSize: 16.5, fontWeight: FontWeight.w900)),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close_rounded, color: Colors.white54), onPressed: () => Navigator.pop(ctx)),
              ]),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Друзья и подписчики Stream Live:', style: TextStyle(color: Colors.white54, fontSize: 12)),
              ),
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
                      leading: CircleAvatar(
                        radius: 20,
                        backgroundColor: f['c'] as Color,
                        child: Text(name.substring(0, 2).toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                      title: Text(name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5)),
                      subtitle: Text('${f['status']} • $nick', style: const TextStyle(color: Colors.white54, fontSize: 11)),
                      trailing: SizedBox(
                        height: 32,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isSent ? Colors.white12 : const Color(0xFFFF2466),
                            foregroundColor: isSent ? Colors.white60 : Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: isSent
                              ? null
                              : () {
                                  setModal(() => sentTo.add(nick));
                                  setState(() {
                                    _shares++;
                                    _chat.add({
                                      'user': UserSession.displayName,
                                      'lvl': 'VIP',
                                      'text': 'пригласил(-а) в эфир $name ($nick)',
                                      'isHost': false,
                                      'system': true,
                                    });
                                  });
                                },
                          child: Text(isSent ? 'Отправлено ✓' : 'Отправить', style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _sendMsg() {
final t = _msgCtrl.text.trim();
if (t.isEmpty) return;
setState(() {
_chat.add({'user': UserSession.displayName, 'lvl': 'VIP', 'text': t, 'isHost': true});
});
_msgCtrl.clear();
}
void _sendGift(String name, int cost, {int? seatIndex}) {
if (widget.bal < cost) {
ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Недостаточно NEON ⚡ в кошельке!')));
return;
}
widget.onSpend(cost);
PlatformRevenue.recordTransaction(title: 'Подарок в голосовом чате ($name)', totalNeon: cost);
setState(() {
if (seatIndex != null && _seats[seatIndex] != null) {
_seats[seatIndex]!['neon'] = (_seats[seatIndex]!['neon'] as int) + cost;
final targetName = _seats[seatIndex]!['name'];
_chat.add({'user': UserSession.displayName, 'lvl': 'VIP', 'text': 'подарил $name ($cost ⚡) участнику $targetName', 'isHost': false, 'system': true});
} else {
_hostNeon += cost;
_chat.add({'user': UserSession.displayName, 'lvl': 'VIP', 'text': 'отправил подарок $name ($cost ⚡ NEON)', 'isHost': false, 'system': true});
}
});
}
void _openGiftsSheet({int? seatIndex}) {
final gifts = [
{'name': 'Роза 🌹', 'cost': 10},
{'name': 'Неон-сердце 💖', 'cost': 50},
{'name': 'Корона 👑', 'cost': 200},
{'name': 'Спорткар 🏎️', 'cost': 500},
];
final targetLabel = (seatIndex != null && _seats[seatIndex] != null)
? 'Подарок для ${_seats[seatIndex]!['name']}'
: 'Подарок Ведущему';
showModalBottomSheet(
context: context,
backgroundColor: const Color(0xFF141620),
shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
builder: (ctx) => Padding(
padding: const EdgeInsets.all(18),
child: Column(mainAxisSize: MainAxisSize.min, children: [
Row(children: [
Text(targetLabel, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
const Spacer(),
Text('Баланс: ${widget.bal} ⚡', style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold, fontSize: 12.5)),
]),
const SizedBox(height: 14),
Row(
children: gifts.map((g) {
final name = g['name'] as String;
final cost = g['cost'] as int;
return Expanded(
child: GestureDetector(
onTap: () {
Navigator.pop(ctx);
_sendGift(name, cost, seatIndex: seatIndex);
},
child: Container(
margin: const EdgeInsets.symmetric(horizontal: 4),
padding: const EdgeInsets.symmetric(vertical: 12),
decoration: BoxDecoration(color: const Color(0xFF1B1E2C), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.4))),
child: Column(children: [
Text(name.split(' ').last, style: const TextStyle(fontSize: 24)),
const SizedBox(height: 4),
Text(name.split(' ').first, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
const SizedBox(height: 2),
Text('$cost ⚡', style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 11, fontWeight: FontWeight.w900)),
]),
),
),
);
}).toList(),
),
]),
),
);
}
void _onSeatTap(int index) {
final seat = _seats[index];
if (seat == null) {
showModalBottomSheet(
context: context,
backgroundColor: const Color(0xFF141620),
shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
builder: (ctx) => SafeArea(
child: Column(mainAxisSize: MainAxisSize.min, children: [
ListTile(
leading: const Icon(Icons.person_add_alt_1_rounded, color: Color(0xFF00F0FF)),
title: const Text('Пригласить гостя на это место', style: TextStyle(color: Colors.white)),
onTap: () {
setState(() => _seats[index] = {
'name': 'Гость #${index + 1}',
'neon': 0,
'muted': false,
'cam': true,
'locked': false,
'photo': 'https://unsplash.com',
'c': const Color(0xFF00695C),
});
Navigator.pop(ctx);
},
),
ListTile(
leading: const Icon(Icons.lock_outline_rounded, color: Colors.amber),
title: const Text('Закрыть кресло на замок', style: TextStyle(color: Colors.amber)),
onTap: () {
setState(() => _seats[index] = {'name': 'Закрыто', 'neon': 0, 'muted': true, 'cam': false, 'locked': true, 'c': const Color(0xFF263238)});
Navigator.pop(ctx);
},
),
]),
),
);
return;
}
if (seat['locked'] == true) {
setState(() => _seats[index] = null);
ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Место ${index + 2} снова открыто!')));
return;
}
showModalBottomSheet(
context: context,
backgroundColor: const Color(0xFF141620),
shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
builder: (ctx) => SafeArea(
child: Column(mainAxisSize: MainAxisSize.min, children: [
ListTile(
leading: const Icon(Icons.card_giftcard_rounded, color: Color(0xFF00F0FF)),
title: Text('Подарить NEON участнику ${seat['name']}', style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold)),
onTap: () {
Navigator.pop(ctx);
_openGiftsSheet(seatIndex: index);
},
),
ListTile(
leading: Icon(seat['cam'] == true ? Icons.videocam_rounded : Icons.videocam_off_rounded, color: const Color(0xFF00E676)),
title: Text(seat['cam'] == true ? 'Выключить камеру участника' : 'Включить камеру участника', style: const TextStyle(color: Colors.white)),
onTap: () {
setState(() => seat['cam'] = !(seat['cam'] == true));
Navigator.pop(ctx);
},
),
ListTile(
leading: Icon(seat['muted'] == true ? Icons.mic_rounded : Icons.mic_off_rounded, color: Colors.white),
title: Text(seat['muted'] == true ? 'Включить микрофон' : 'Отключить микрофон', style: const TextStyle(color: Colors.white)),
onTap: () {
setState(() => seat['muted'] = !(seat['muted'] == true));
Navigator.pop(ctx);
},
),
ListTile(
leading: const Icon(Icons.person_remove_rounded, color: Color(0xFFFF2466)),
title: const Text('Освободить место', style: TextStyle(color: Color(0xFFFF2466))),
onTap: () {
setState(() => _seats[index] = null);
Navigator.pop(ctx);
},
),
]),
),
);
}
Widget _buildHostAvatar(String initials, double radius) {
final path = UserSession.avatarPath;
if (path != null && File(path).existsSync()) {
return CircleAvatar(
radius: radius,
backgroundImage: FileImage(File(path)),
);
}
return CircleAvatar(
radius: radius,
backgroundColor: const Color(0xFF10121A),
child: Text(initials, style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: radius * 0.58)),
);
}
@override
Widget build(BuildContext context) {
final hostInitials = UserSession.displayName.length >= 2
? UserSession.displayName.substring(0, 2).toUpperCase()
: UserSession.displayName.toUpperCase();
return Scaffold(
backgroundColor: const Color(0xFF080A10),
body: GestureDetector(
onDoubleTap: () => _triggerSticker(QuickStickersStore.getQuickStickers().last),
child: Stack(
fit: StackFit.expand,
children: [
Container(
decoration: const BoxDecoration(
gradient: RadialGradient(
center: Alignment(0, -0.35),
radius: 1.1,
colors: [Color(0xFF132232), Color(0xFF0B0C12), Color(0xFF06070B)],
),
),
child: SafeArea(
child: Column(
children: [
Padding(
padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
child: Row(children: [
GestureDetector(
onTap: _pickHostAvatar,
child: Container(
padding: const EdgeInsets.fromLTRB(4, 4, 10, 4),
decoration: BoxDecoration(color: Colors.black.withOpacity(0.45), borderRadius: BorderRadius.circular(24), border: Border.all(color: Colors.white12)),
child: Row(children: [
_buildHostAvatar(hostInitials, 16),
const SizedBox(width: 7),
Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Text(UserSession.displayName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
Row(children: [
const Icon(Icons.favorite_rounded, color: Color(0xFFFF2466), size: 12),
const SizedBox(width: 3),
Text('$_likes', style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
]),
]),
const SizedBox(width: 8),
Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: const Color(0xFFFF2466), borderRadius: BorderRadius.circular(14)), child: const Text('Эфир', style: TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold))),
]),
),
),
const Spacer(),
Container(
padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
decoration: BoxDecoration(color: Colors.black.withOpacity(0.45), borderRadius: BorderRadius.circular(16)),
child: Row(children: [const Icon(Icons.visibility_rounded, color: Colors.white70, size: 14), const SizedBox(width: 4), Text('$_viewers', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12))]),
),
const SizedBox(width: 6),
GestureDetector(
onTap: widget.onClose,
child: Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: Colors.black.withOpacity(0.45), shape: BoxShape.circle), child: const Icon(Icons.close_rounded, color: Colors.white, size: 20)),
),
]),
),
Padding(
padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
child: Row(children: [
Container(
padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
decoration: BoxDecoration(color: Colors.black.withOpacity(0.4), borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.amber.withOpacity(0.35))),
child: const Row(children: [Icon(Icons.local_fire_department_rounded, color: Colors.amber, size: 14), SizedBox(width: 4), Text('Ежедневный рейтинг', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600))]),
),
if (_currentTrackName != null) ...[
const SizedBox(width: 6),
Expanded(
child: GestureDetector(
onTap: _openDjMusicDeck,
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
decoration: BoxDecoration(color: const Color(0xFFFF2466).withOpacity(0.25), borderRadius: BorderRadius.circular(12)),
child: Text('${_isPlayingMusic ? '🎵' : '⏸️'} $_currentTrackName', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.bold)),
),
),
),
] else
const Spacer(),
const SizedBox(width: 6),
Container(
padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
decoration: BoxDecoration(color: const Color(0xFF00F0FF).withOpacity(0.14), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.4))),
child: const Row(children: [Icon(Icons.shield_rounded, color: Color(0xFF00F0FF), size: 14), SizedBox(width: 4), Text('Клан', style: TextStyle(color: Color(0xFF00F0FF), fontSize: 11, fontWeight: FontWeight.bold))]),
),
]),
),
const SizedBox(height: 8),
// Центральный слот ведущего с главным фото или живой камерой
GestureDetector(
onTap: _openHostControls,
child: Column(children: [
Stack(clipBehavior: Clip.none, children: [
AnimatedContainer(
duration: const Duration(milliseconds: 500),
padding: const EdgeInsets.all(3.5),
decoration: BoxDecoration(
shape: BoxShape.circle,
gradient: const LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)]),
boxShadow: [if (!_micMuted || _cameraOn) BoxShadow(color: const Color(0xFF00F0FF).withOpacity(_pulse ? 0.65 : 0.2), blurRadius: _pulse ? 24 : 10, spreadRadius: _pulse ? 4 : 1)],
),
child: _cameraOn
? ClipOval(
child: SizedBox(
width: 82,
height: 82,
child: LiveCameraView(lensIndex: _lensIndex, releaseOnDispose: false),
),
)
: _buildHostAvatar(hostInitials, 41),
),
if (_cameraOn)
Positioned(
top: -2,
left: -4,
child: GestureDetector(
onTap: _switchLens,
child: Container(
padding: const EdgeInsets.all(5),
decoration: const BoxDecoration(color: Color(0xFF00F0FF), shape: BoxShape.circle),
child: const Icon(Icons.flip_camera_ios_rounded, color: Colors.black, size: 14),
),
),
),
Positioned(
bottom: -2,
right: -2,
child: Container(
padding: const EdgeInsets.all(4),
decoration: BoxDecoration(color: _micMuted ? const Color(0xFFFF2466) : const Color(0xFF00E676), shape: BoxShape.circle),
child: Icon(_micMuted ? Icons.mic_off_rounded : Icons.mic_rounded, color: Colors.black, size: 13),
),
),
]),
const SizedBox(height: 5),
Text(widget.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12.5)),
Text(
_cameraOn ? 'Ведущий • Камера ВКЛ' : 'Ведущий • Нажмите для фото/камеры',
style: const TextStyle(color: Color(0xFF00F0FF), fontSize: 10.5, fontWeight: FontWeight.w600),
),
]),
),
const SizedBox(height: 10),
// 8 слотов участников с главными фото и индикатором камеры
Padding(
padding: const EdgeInsets.symmetric(horizontal: 10),
child: GridView.builder(
shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: 8,
gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 0.78),
itemBuilder: (ctx, i) {
final seat = _seats[i];
if (seat == null) {
return GestureDetector(
onTap: () => _onSeatTap(i),
child: Column(children: [
Container(width: 54, height: 54, decoration: BoxDecoration(color: Colors.white.withOpacity(0.07), shape: BoxShape.circle, border: Border.all(color: Colors.white12)), child: const Icon(Icons.add_rounded, color: Colors.white54, size: 26)),
const SizedBox(height: 4),
Text('Место ${i + 2}', style: const TextStyle(color: Colors.white38, fontSize: 10)),
]),
);
}
if (seat['locked'] == true) {
return GestureDetector(
onTap: () => _onSeatTap(i),
child: Column(children: [
Container(width: 54, height: 54, decoration: BoxDecoration(color: Colors.white.withOpacity(0.04), shape: BoxShape.circle, border: Border.all(color: Colors.amber.withOpacity(0.35))), child: const Icon(Icons.lock_rounded, color: Colors.amber, size: 22)),
const SizedBox(height: 4),
const Text('Закрыто', style: TextStyle(color: Colors.amber, fontSize: 10)),
]),
);
}
final sName = seat['name'] as String;
final muted = seat['muted'] == true;
final camOn = seat['cam'] == true;
final photoUrl = seat['photo'] as String?;
return GestureDetector(
onTap: () => _onSeatTap(i),
child: Column(children: [
Stack(clipBehavior: Clip.none, children: [
AnimatedContainer(
duration: const Duration(milliseconds: 500),
padding: const EdgeInsets.all(2),
decoration: BoxDecoration(
shape: BoxShape.circle,
border: Border.all(color: camOn ? const Color(0xFFFF2466) : (muted ? Colors.white24 : const Color(0xFF00F0FF)), width: 1.6),
boxShadow: [if (!muted && _pulse) BoxShadow(color: const Color(0xFF00F0FF).withOpacity(0.4), blurRadius: 10)],
),
child: CircleAvatar(
radius: 25,
backgroundColor: seat['c'] as Color,
backgroundImage: photoUrl != null ? NetworkImage(photoUrl) : null,
child: photoUrl == null
? Text(sName.substring(0, 2).toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13))
: null,
),
),
if (camOn)
Positioned(
top: -2,
left: -2,
child: Container(
padding: const EdgeInsets.all(3),
decoration: const BoxDecoration(color: Color(0xFF00F0FF), shape: BoxShape.circle),
child: const Icon(Icons.videocam_rounded, color: Colors.black, size: 10),
),
),
if (muted)
Positioned(
bottom: -2,
right: -2,
child: Container(
padding: const EdgeInsets.all(3),
decoration: const BoxDecoration(color: Color(0xFFFF2466), shape: BoxShape.circle),
child: const Icon(Icons.mic_off_rounded, color: Colors.white, size: 10),
),
),
]),
const SizedBox(height: 3),
Text(sName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w600)),
Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.bolt_rounded, color: Color(0xFF00F0FF), size: 11), Text('${seat['neon']}', style: const TextStyle(color: Colors.white70, fontSize: 9.5))]),
]),
);
},
),
),
const SizedBox(height: 6),
Expanded(
child: ListView.builder(
padding: const EdgeInsets.symmetric(horizontal: 12),
itemCount: _chat.length,
itemBuilder: (ctx, i) {
final m = _chat[i];
final isSys = m['system'] == true;
final isHost = m['isHost'] == true;
return Container(
margin: const EdgeInsets.only(bottom: 6),
padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
decoration: BoxDecoration(color: Colors.black.withOpacity(0.38), borderRadius: BorderRadius.circular(14)),
child: RichText(
text: TextSpan(children: [
if (!isSys)
WidgetSpan(
alignment: PlaceholderAlignment.middle,
child: Container(
margin: const EdgeInsets.only(right: 6),
padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
decoration: BoxDecoration(color: isHost ? const Color(0xFFFF2466) : const Color(0xFF00F0FF).withOpacity(0.25), borderRadius: BorderRadius.circular(6)),
child: Text(isHost ? 'Ведущий' : '⚡ ${m['lvl']}', style: TextStyle(color: isHost ? Colors.white : const Color(0xFF00F0FF), fontSize: 9.5, fontWeight: FontWeight.bold)),
),
),
TextSpan(text: '${m['user']} ', style: const TextStyle(color: Color(0xFF00F0FF), fontWeight: FontWeight.bold, fontSize: 12)),
TextSpan(text: m['text'] as String, style: TextStyle(color: isSys ? Colors.white70 : Colors.white, fontSize: 12.5)),
]),
),
);
},
),
),
if (_showEmojiBar)
LiveEmojiBar(onSelect: _spawnReaction),
Padding(
padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
child: Row(children: [
Expanded(
child: Container(
height: 40,
padding: const EdgeInsets.symmetric(horizontal: 14),
decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
child: Row(children: [
Expanded(
child: TextField(
controller: _msgCtrl,
onSubmitted: (val) => _sendMsg(),
style: const TextStyle(color: Colors.white, fontSize: 13),
decoration: const InputDecoration(hintText: 'Введите сообщ...', hintStyle: TextStyle(color: Colors.white54, fontSize: 13), border: InputBorder.none, isDense: true),
),
),
GestureDetector(onTap: _sendMsg, child: const Icon(Icons.send_rounded, color: Color(0xFF00F0FF), size: 19)),
]),
),
),
const SizedBox(width: 6),
// Кнопка включения/переключения камеры ведущего
GestureDetector(
onTap: _toggleCamera,
onLongPress: _switchLens,
child: Container(
padding: const EdgeInsets.all(9),
decoration: BoxDecoration(
color: _cameraOn ? const Color(0xFF00F0FF).withOpacity(0.28) : Colors.white.withOpacity(0.1),
shape: BoxShape.circle,
),
child: Icon(_cameraOn ? Icons.videocam_rounded : Icons.videocam_off_rounded, color: _cameraOn ? const Color(0xFF00F0FF) : Colors.white, size: 19),
),
),
const SizedBox(width: 6),
GestureDetector(
onTap: () => setState(() => _showEmojiBar = !_showEmojiBar),
child: Container(
padding: const EdgeInsets.all(9),
decoration: BoxDecoration(color: _showEmojiBar ? const Color(0xFFFF2466).withOpacity(0.3) : Colors.white.withOpacity(0.1), shape: BoxShape.circle),
child: const Text('😊', style: TextStyle(fontSize: 17)),
),
),
const SizedBox(width: 6),
GestureDetector(
onTap: _openDjMusicDeck,
child: Container(
padding: const EdgeInsets.all(9),
decoration: BoxDecoration(color: _isPlayingMusic ? const Color(0xFF00F0FF).withOpacity(0.25) : Colors.white.withOpacity(0.1), shape: BoxShape.circle),
child: const Icon(Icons.music_note_rounded, color: Color(0xFF00F0FF), size: 19),
),
),
const SizedBox(width: 6),
GestureDetector(
onTap: () => _openGiftsSheet(),
child: Container(
padding: const EdgeInsets.all(9),
decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF00F0FF), Color(0xFFFF2466)])),
child: const Icon(Icons.card_giftcard_rounded, color: Colors.white, size: 19),
),
),
const SizedBox(width: 6),
GestureDetector(
onTap: _openShareSheet,
child: Stack(
clipBehavior: Clip.none,
children: [
Container(
padding: const EdgeInsets.all(9),
decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), shape: BoxShape.circle),
child: const Icon(Icons.reply_rounded, color: Colors.white, size: 19),
),
Positioned(
bottom: -3,
right: -3,
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
decoration: BoxDecoration(color: const Color(0xFFFF2466), borderRadius: BorderRadius.circular(8)),
child: Text('$_shares', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
),
),
],
),
),
]),
),
],
),
),
),
LiveReactionsLayer(
items: _floatingEmojis,
onComplete: (id) => setState(() => _floatingEmojis.removeWhere((e) => e.id == id)),
),
],
),
),
);
}
}
