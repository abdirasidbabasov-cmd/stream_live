import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

class StickerDef {
  final String id;
  final String name;
  final String gifUrl;
  final String assetFallback;
  final String soundType;

  const StickerDef({
    required this.id,
    required this.name,
    required this.gifUrl,
    required this.assetFallback,
    required this.soundType,
  });
}

// Настоящие живые анимированные GIF-персонажи с прозрачным фоном
const List<StickerDef> allStreamStickers = [
  StickerDef(
    id: 'queen_win',
    name: 'Победа!',
    gifUrl: 'https://githubusercontent.com',
    assetFallback: 'assets/stickers/queen_win.gif',
    soundType: 'fanfare',
  ),
  StickerDef(
    id: 'cyber_cool',
    name: 'На стиле',
    gifUrl: 'https://githubusercontent.com',
    assetFallback: 'assets/stickers/cyber_cool.gif',
    soundType: 'zap',
  ),
  StickerDef(
    id: 'lady_lux',
    name: 'Шикарно',
    gifUrl: 'https://githubusercontent.com',
    assetFallback: 'assets/stickers/lady_lux.gif',
    soundType: 'chime',
  ),
  StickerDef(
    id: 'shock_boy',
    name: 'Ой-ой!',
    gifUrl: 'https://githubusercontent.com',
    assetFallback: 'assets/stickers/shock_boy.gif',
    soundType: 'laugh',
  ),
  StickerDef(
    id: 'facepalm',
    name: 'Ну да...',
    gifUrl: 'https://githubusercontent.com',
    assetFallback: 'assets/stickers/facepalm.gif',
    soundType: 'clap',
  ),
  StickerDef(
    id: 'neon_love',
    name: 'Супер!',
    gifUrl: 'https://githubusercontent.com',
    assetFallback: 'assets/stickers/neon_love.gif',
    soundType: 'chime',
  ),
  StickerDef(
    id: 'dj_pro',
    name: 'Ржач',
    gifUrl: 'https://githubusercontent.com',
    assetFallback: 'assets/stickers/dj_pro.gif',
    soundType: 'laugh',
  ),
  StickerDef(
    id: 'wave_hi',
    name: 'Привет!',
    gifUrl: 'https://githubusercontent.com',
    assetFallback: 'assets/stickers/wave_hi.gif',
    soundType: 'fanfare',
  ),
];

class StickerSoundEngine {
  static bool soundEnabled = true;
  static VideoPlayerController? _fxPlayer;

  static Future<void> playVoice(String type) async {
    HapticFeedback.mediumImpact();
    if (!soundEnabled) return;
    try {
      final file = File('${Directory.systemTemp.path}/sl_3d_$type.wav');
      if (!await file.exists()) {
        await file.writeAsBytes(_buildWavBytes(type), flush: true);
      }
      await _fxPlayer?.dispose();
      final ctrl = VideoPlayerController.file(file);
      await ctrl.initialize();
      await ctrl.setVolume(1.0);
      await ctrl.play();
      _fxPlayer = ctrl;
    } catch (_) {}
  }

  static Uint8List _buildWavBytes(String type) {
    const int sampleRate = 16000;
    final double durationSec = type == 'laugh' ? 0.95 : 0.65;
    final int numSamples = (sampleRate * durationSec).toInt();
    final samples = Int16List(numSamples);

    for (int i = 0; i < numSamples; i++) {
      final double t = i / sampleRate;
      double val = 0.0;
      if (type == 'laugh') {
        final double syllable = (t * 5.2) % 1.0;
        final double env = syllable < 0.65 ? sin((syllable / 0.65) * pi) : 0.0;
        final double pitch = 350.0 + (1.0 - syllable) * 140.0 - (t * 55.0);
        val = (sin(2 * pi * pitch * t) * 0.6 + sin(2 * pi * pitch * 2.0 * t) * 0.3) * env;
      } else if (type == 'fanfare') {
        final double freq = t < 0.18 ? 523.25 : (t < 0.36 ? 659.25 : 783.99);
        final double env = exp(-(t % 0.18) * 4.0);
        val = (sin(2 * pi * freq * t) + 0.4 * sin(2 * pi * freq * 2 * t)) * env;
      } else if (type == 'zap') {
        final double env = exp(-t * 5.5);
        final double freq = 1100.0 * exp(-t * 4.2);
        val = sin(2 * pi * freq * t) * env;
      } else if (type == 'clap') {
        final double beat = (t * 6.0) % 1.0;
        final double env = exp(-beat * 14.0);
        val = sin(2 * pi * (480.0 + (i % 7) * 190.0) * t) * env;
      } else {
        final double freq = t < 0.22 ? 660.0 : 880.0;
        final double env = exp(-(t % 0.22) * 6.0);
        val = sin(2 * pi * freq * t) * env;
      }
      samples[i] = (val.clamp(-1.0, 1.0) * 26000).toInt();
    }

    final int dataSize = numSamples * 2;
    final header = ByteData(44);
    header.setUint32(0, 0x52494646, Endian.big);
    header.setUint32(4, 36 + dataSize, Endian.little);
    header.setUint32(8, 0x57415645, Endian.big);
    header.setUint32(12, 0x666d7420, Endian.big);
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, 1, Endian.little);
    header.setUint16(22, 1, Endian.little);
    header.setUint32(24, sampleRate, Endian.little);
    header.setUint32(28, sampleRate * 2, Endian.little);
    header.setUint16(32, 2, Endian.little);
    header.setUint16(34, 16, Endian.little);
    header.setUint32(36, 0x64617461, Endian.big);
    header.setUint32(40, dataSize, Endian.little);

    final out = BytesBuilder();
    out.add(header.buffer.asUint8List());
    out.add(samples.buffer.asUint8List());
    return out.toBytes();
  }
}

class QuickStickersStore {
  static List<String> quickIds = ['queen_win', 'cyber_cool', 'lady_lux', 'shock_boy', 'facepalm', 'neon_love'];
  static Map<String, String> customPaths = {};

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('sl_3d_stickers_v5');
    if (saved != null && saved.length == 6) quickIds = saved;
    for (int i = 0; i < 6; i++) {
      final p = prefs.getString('sl_custom_stk_$i');
      if (p != null && File(p).existsSync()) {
        customPaths['slot_$i'] = p;
      }
    }
  }

  static Future<void> setSlot(int idx, String stickerId) async {
    if (idx < 0 || idx >= 6) return;
    quickIds[idx] = stickerId;
    customPaths.remove('slot_$idx');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('sl_3d_stickers_v5', quickIds);
    await prefs.remove('sl_custom_stk_$idx');
  }

  static Future<void> setCustomSlot(int idx, String filePath) async {
    if (idx < 0 || idx >= 6) return;
    customPaths['slot_$idx'] = filePath;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sl_custom_stk_$idx', filePath);
  }

  static List<StickerDef> getQuickStickers() {
    return List.generate(
      6,
      (i) => allStreamStickers.firstWhere((s) => s.id == quickIds[i], orElse: () => allStreamStickers.first),
    );
  }
}

class AnimatedChibiSticker extends StatelessWidget {
  final StickerDef sticker;
  final String? customFilePath;
  final double size;

  const AnimatedChibiSticker({
    super.key,
    required this.sticker,
    this.customFilePath,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final hasCustom = customFilePath != null && File(customFilePath!).existsSync();
    return SizedBox(
      width: size,
      height: size,
      child: hasCustom
          ? ClipOval(
              child: Image.file(
                File(customFilePath!),
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
            )
          : Image.network(
              sticker.gifUrl,
              fit: BoxFit.contain,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => Image.asset(
                sticker.assetFallback,
                fit: BoxFit.contain,
                gaplessPlayback: true,
              ),
            ),
    );
  }
}

class FloatingEmojiItem {
  final int id;
  final StickerDef sticker;
  final String? customFilePath;
  final double startX;
  final double drift;
  final double size;

  FloatingEmojiItem({
    required this.id,
    required this.sticker,
    this.customFilePath,
    required this.startX,
    required this.drift,
    required this.size,
  });
}

class LiveReactionsLayer extends StatelessWidget {
  final List<FloatingEmojiItem> items;
  final Function(int id) onComplete;

  const LiveReactionsLayer({super.key, required this.items, required this.onComplete});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: items
            .map((item) => _AnimatedHeroSticker(key: ValueKey(item.id), item: item, onDone: () => onComplete(item.id)))
            .toList(),
      ),
    );
  }
}

class _AnimatedHeroSticker extends StatefulWidget {
  final FloatingEmojiItem item;
  final VoidCallback onDone;

  const _AnimatedHeroSticker({super.key, required this.item, required this.onDone});

  @override
  State<_AnimatedHeroSticker> createState() => _AnimatedHeroStickerState();
}

class _AnimatedHeroStickerState extends State<_AnimatedHeroSticker> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2500))
      ..forward().whenComplete(() {
        if (mounted) widget.onDone();
});
}
@override
void dispose() {
_ctrl.dispose();
super.dispose();
}
@override
Widget build(BuildContext context) {
final size = MediaQuery.of(context).size;
final st = widget.item.sticker;
return AnimatedBuilder(
animation: _ctrl,
builder: (context, child) {
final t = _ctrl.value;
final bounce = t < 0.2 ? Curves.elasticOut.transform((t / 0.2).clamp(0.0, 1.0)) : 1.0 + sin(t * pi * 3) * 0.05;
final opacity = t < 0.1 ? (t / 0.1) : (t > 0.8 ? (1.0 - (t - 0.8) / 0.2) : 1.0);
return Positioned(
top: size.height * 0.15 - (t * 36),
left: (size.width / 2) - 70,
child: Opacity(
opacity: opacity.clamp(0.0, 1.0),
child: Transform.scale(
scale: bounce,
child: Column(mainAxisSize: MainAxisSize.min, children: [
AnimatedChibiSticker(
sticker: st,
customFilePath: widget.item.customFilePath,
size: 135,
),
const SizedBox(height: 4),
Container(
padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
decoration: BoxDecoration(
color: Colors.black.withOpacity(0.75),
borderRadius: BorderRadius.circular(12),
border: Border.all(color: Colors.white24),
),
child: Row(mainAxisSize: MainAxisSize.min, children: [
if (StickerSoundEngine.soundEnabled) ...[
const Icon(Icons.volume_up_rounded, color: Colors.white70, size: 12),
const SizedBox(width: 4),
],
Text(st.name, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
]),
),
]),
),
),
);
},
);
}
}
class RadialQuickStickerWheel extends StatefulWidget {
final Function(StickerDef sticker) onTrigger;
final VoidCallback onClose;
const RadialQuickStickerWheel({super.key, required this.onTrigger, required this.onClose});
@override
State<RadialQuickStickerWheel> createState() => _RadialQuickStickerWheelState();
}
class _RadialQuickStickerWheelState extends State<RadialQuickStickerWheel> with TickerProviderStateMixin {
late final AnimationController _rollCtrl;
int _pressedIdx = -1;
@override
void initState() {
super.initState();
_rollCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 480))..forward();
QuickStickersStore.load().then((_) {
if (mounted) setState(() {});
});
}
@override
void dispose() {
_rollCtrl.dispose();
super.dispose();
}
Future<void> _rollOutClose() async {
await _rollCtrl.reverse();
if (mounted) widget.onClose();
}
void _openSlotEditor(int slotIndex) {
showModalBottomSheet(
context: context,
backgroundColor: const Color(0xFF171922),
shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
builder: (ctx) => Padding(
padding: const EdgeInsets.all(16),
child: Column(mainAxisSize: MainAxisSize.min, children: [
SizedBox(
width: double.infinity,
height: 44,
child: ElevatedButton.icon(
style: ElevatedButton.styleFrom(
backgroundColor: Colors.white12,
foregroundColor: Colors.white,
shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
),
onPressed: () async {
final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
if (picked != null) {
await QuickStickersStore.setCustomSlot(slotIndex, picked.path);
if (mounted) setState(() {});
if (ctx.mounted) Navigator.pop(ctx);
}
},
icon: const Icon(Icons.add_photo_alternate_rounded, size: 20),
label: Text('Загрузить свой стикер / GIF в слот #${slotIndex + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
),
),
const SizedBox(height: 12),
SizedBox(
height: 210,
child: GridView.builder(
itemCount: allStreamStickers.length,
gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 0.85),
itemBuilder: (c, i) {
final st = allStreamStickers[i];
final sel = QuickStickersStore.quickIds[slotIndex] == st.id && !QuickStickersStore.customPaths.containsKey('slot$slotIndex');
return GestureDetector(
onTap: () async {
await QuickStickersStore.setSlot(slotIndex, st.id);
StickerSoundEngine.playVoice(st.soundType);
if (mounted) setState(() {});
if (ctx.mounted) Navigator.pop(ctx);
},
child: Container(
decoration: BoxDecoration(
color: sel ? Colors.white.withOpacity(0.16) : const Color(0xFF212430),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: sel ? Colors.white70 : Colors.white12),
),
child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
AnimatedChibiSticker(sticker: st, size: 50),
const SizedBox(height: 3),
Text(st.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.bold)),
]),
),
);
},
),
),
]),
),
);
}
Widget _glassCell(int idx, StickerDef st, double counterAngle) {
final isPressed = _pressedIdx == idx;
final customPath = QuickStickersStore.customPaths['slot$idx'];
return Transform.rotate(
angle: counterAngle,
child: GestureDetector(
onTapDown: (_) => setState(() => _pressedIdx = idx),
onTapUp: (_) {
Future.delayed(const Duration(milliseconds: 140), () {
if (mounted) setState(() => _pressedIdx = -1);
});
StickerSoundEngine.playVoice(st.soundType);
widget.onTrigger(st);
},
onTapCancel: () => setState(() => _pressedIdx = -1),
onLongPress: () => _openSlotEditor(idx),
child: AnimatedScale(
scale: isPressed ? 1.22 : 1.0,
duration: const Duration(milliseconds: 140),
curve: Curves.easeOutBack,
child: Stack(clipBehavior: Clip.none, children: [
Container(
width: 54,
height: 54,
decoration: BoxDecoration(
shape: BoxShape.circle,
color: Colors.white.withOpacity(isPressed ? 0.24 : 0.10),
border: Border.all(
color: Colors.white.withOpacity(isPressed ? 0.65 : 0.22),
width: 1.2,
),
),
child: Center(
child: AnimatedChibiSticker(sticker: st, customFilePath: customPath, size: 46),
),
),
Positioned(
bottom: -2,
right: -2,
child: GestureDetector(
onTap: () => _openSlotEditor(idx),
child: Container(
padding: const EdgeInsets.all(2.5),
decoration: BoxDecoration(
color: const Color(0xFF181A22).withOpacity(0.92),
shape: BoxShape.circle,
border: Border.all(color: Colors.white38, width: 1.0),
),
child: const Icon(Icons.sync_rounded, color: Colors.white70, size: 9.5),
),
),
),
]),
),
),
);
}
@override
Widget build(BuildContext context) {
final list = QuickStickersStore.getQuickStickers();
final rollCurve = CurvedAnimation(
parent: _rollCtrl,
curve: Curves.easeOutBack,
reverseCurve: Curves.easeInBack,
);
return AnimatedBuilder(
animation: rollCurve,
builder: (context, _) {
final v = rollCurve.value;
final slideX = (1.0 - v.clamp(0.0, 1.0)) * 195.0;
final wheelAngle = (1.0 - v) * pi;
final opacity = v.clamp(0.0, 1.0);
return Transform.translate(
offset: Offset(slideX, 0),
child: Opacity(
opacity: opacity,
child: SizedBox(
width: 200,
height: 290,
child: Stack(
clipBehavior: Clip.none,
children: [
Transform.rotate(
alignment: Alignment.centerRight,
angle: wheelAngle,
child: Stack(
clipBehavior: Clip.none,
children: [
Positioned(
right: 0,
top: 0,
bottom: 0,
width: 180,
child: ClipPath(
clipper: _SemiCircleClipper(),
child: BackdropFilter(
filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
child: CustomPaint(
painter: _CleanGlassWheelPainter(),
),
),
),
),
Positioned(right: 26, top: 20, child: _glassCell(0, list[0], -wheelAngle)),
Positioned(right: 106, top: 64, child: _glassCell(1, list[1], -wheelAngle)),
Positioned(right: 106, top: 178, child: _glassCell(2, list[2], -wheelAngle)),
Positioned(right: 26, top: 222, child: _glassCell(3, list[3], -wheelAngle)),
Positioned(right: 38, top: 86, child: _glassCell(4, list[4], -wheelAngle)),
Positioned(right: 38, top: 156, child: _glassCell(5, list[5], -wheelAngle)),
],
),
),
Positioned(
right: 0,
top: 82,
child: GestureDetector(
onTap: () => setState(() => StickerSoundEngine.soundEnabled = !StickerSoundEngine.soundEnabled),
child: Container(
width: 25,
height: 32,
decoration: BoxDecoration(
color: Colors.black.withOpacity(0.55),
borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
border: Border.all(color: Colors.white24),
),
child: Icon(
StickerSoundEngine.soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
color: StickerSoundEngine.soundEnabled ? Colors.white : Colors.white38,
size: 14,
),
),
),
),
Positioned(
right: 0,
top: 122,
child: GestureDetector(
onTap: _rollOutClose,
child: Container(
width: 25,
height: 46,
decoration: BoxDecoration(
color: Colors.black.withOpacity(0.55),
borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
border: Border.all(color: Colors.white24),
),
child: const Icon(Icons.chevron_right_rounded, color: Colors.white70, size: 20),
),
),
),
],
),
),
),
);
},
);
}
}
class _SemiCircleClipper extends CustomClipper<Path> {
@override
Path getClip(Size size) {
final center = Offset(size.width, size.height / 2);
final outerRect = Rect.fromCircle(center: center, radius: size.height / 2);
return Path()
..moveTo(center.dx, center.dy - size.height / 2)
..arcTo(outerRect, -pi / 2, -pi, false)
..lineTo(center.dx, center.dy + size.height / 2)
..close();
}
@override
bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
class _CleanGlassWheelPainter extends CustomPainter {
@override
void paint(Canvas canvas, Size size) {
final center = Offset(size.width, size.height / 2);
final outerRect = Rect.fromCircle(center: center, radius: size.height / 2);
final innerRect = Rect.fromCircle(center: center, radius: size.height * 0.27);
final glassFill = Paint()
..color = const Color(0xFF14161D).withOpacity(0.68)
..style = PaintingStyle.fill;
final borderPaint = Paint()
..color = Colors.white.withOpacity(0.18)
..style = PaintingStyle.stroke
..strokeWidth = 1.2;
final path = Path()
..moveTo(center.dx, center.dy - size.height / 2)
..arcTo(outerRect, -pi / 2, -pi, false)
..lineTo(center.dx, center.dy + size.height / 2)
..close();
canvas.drawPath(path, glassFill);
canvas.drawPath(path, borderPaint);
canvas.drawArc(innerRect, -pi / 2, -pi, false, borderPaint);
for (final deg in [-135.0, -180.0, 135.0]) {
final rad = deg * pi / 180;
canvas.drawLine(
Offset(center.dx + cos(rad) * (size.height * 0.27), center.dy + sin(rad) * (size.height * 0.27)),
Offset(center.dx + cos(rad) * (size.height / 2), center.dy + sin(rad) * (size.height / 2)),
borderPaint,
);
}
}
@override
bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
