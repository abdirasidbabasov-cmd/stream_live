import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

class StickerDef {
  final String id;
  final String emoji;
  final String name;
  final Color glow;
  final String soundType;

  const StickerDef({
    required this.id,
    required this.emoji,
    required this.name,
    required this.glow,
    required this.soundType,
  });
}

const List<StickerDef> allStreamStickers = [
  StickerDef(id: 'laugh', emoji: '🤣', name: 'Ржач', glow: Colors.amberAccent, soundType: 'laugh'),
  StickerDef(id: 'dragon', emoji: '🐲', name: 'Дракон', glow: Color(0xFFFF2466), soundType: 'roar'),
  StickerDef(id: 'king', emoji: '👑', name: 'Король', glow: Colors.amber, soundType: 'fanfare'),
  StickerDef(id: 'bolt', emoji: '⚡', name: 'NEON', glow: Color(0xFF00F0FF), soundType: 'zap'),
  StickerDef(id: 'fire', emoji: '🔥', name: 'Огонь', glow: Color(0xFFFF6D00), soundType: 'roar'),
  StickerDef(id: 'heart', emoji: '💖', name: 'Лайк', glow: Color(0xFFFF2466), soundType: 'chime'),
  StickerDef(id: 'clap', emoji: '👏', name: 'Браво', glow: Color(0xFF00F0FF), soundType: 'clap'),
  StickerDef(id: 'party', emoji: '🎉', name: 'Салют', glow: Colors.pinkAccent, soundType: 'fanfare'),
  StickerDef(id: 'ninja', emoji: '🥷', name: 'Тень', glow: Color(0xFF00E5FF), soundType: 'zap'),
  StickerDef(id: 'robot', emoji: '🤖', name: 'Бот', glow: Color(0xFF00E676), soundType: 'zap'),
  StickerDef(id: 'alien', emoji: '👾', name: 'Геймер', glow: Color(0xFFD500F9), soundType: 'zap'),
  StickerDef(id: 'rocket', emoji: '🚀', name: 'В Топ', glow: Color(0xFFFF3D00), soundType: 'fanfare'),
  StickerDef(id: 'cool', emoji: '😎', name: 'Стиль', glow: Color(0xFF00B0FF), soundType: 'chime'),
  StickerDef(id: 'love', emoji: '😍', name: 'Любовь', glow: Color(0xFFFF1744), soundType: 'chime'),
  StickerDef(id: 'bomb', emoji: '💥', name: 'Бум', glow: Colors.orangeAccent, soundType: 'roar'),
  StickerDef(id: 'wolf', emoji: '🐺', name: 'Волк', glow: Color(0xFF00F0FF), soundType: 'roar'),
];

class StickerSoundEngine {
  static bool soundEnabled = true;
  static VideoPlayerController? _fxPlayer;

  static Future<void> playVoice(String type) async {
    HapticFeedback.mediumImpact();
    if (!soundEnabled) return;
    try {
      final file = File('${Directory.systemTemp.path}/sl_fx_$type.wav');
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
        final double pitch = 340.0 + (1.0 - syllable) * 140.0 - (t * 60.0);
        val = (sin(2 * pi * pitch * t) * 0.6 + sin(2 * pi * pitch * 2.0 * t) * 0.3 + sin(2 * pi * 920.0 * t) * 0.15) * env;
      } else if (type == 'roar') {
        final double env = exp(-t * 3.5);
        final double freq = 135.0 - t * 65.0 + sin(t * 45.0) * 18.0;
        val = (sin(2 * pi * freq * t) + 0.5 * sin(2 * pi * freq * 1.5 * t)) * env;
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
  static List<String> quickIds = ['laugh', 'dragon', 'king', 'bolt', 'fire', 'heart'];

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('sl_quick_stickers');
    if (saved != null && saved.length == 6) quickIds = saved;
  }

  static Future<void> setSlot(int idx, String stickerId) async {
    if (idx < 0 || idx >= 6) return;
    quickIds[idx] = stickerId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('sl_quick_stickers', quickIds);
  }

  static List<StickerDef> getQuickStickers() {
    return List.generate(
      6,
      (i) => allStreamStickers.firstWhere((s) => s.id == quickIds[i], orElse: () => allStreamStickers.first),
    );
  }
}

class FloatingEmojiItem {
  final int id;
  final String emoji;
  final String label;
  final Color glow;
  final double startX;
  final double drift;
  final double size;

  FloatingEmojiItem({
    required this.id,
    required this.emoji,
    this.label = '',
    this.glow = const Color(0xFF00F0FF),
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
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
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
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = _ctrl.value;
        final bounce = t < 0.2 ? Curves.elasticOut.transform((t / 0.2).clamp(0.0, 1.0)) : 1.0 + sin(t * pi * 3) * 0.08;
        final opacity = t < 0.1 ? (t / 0.1) : (t > 0.78 ? (1.0 - (t - 0.78) / 0.22) : 1.0);
        return Positioned(
          top: size.height * 0.19 - (t * 45),
          left: (size.width / 2) - 54,
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Transform.rotate(
              angle: sin(t * pi * 4) * 0.12,
              child: Transform.scale(
                scale: bounce,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [widget.item.glow.withOpacity(0.55), Colors.transparent]),
                      boxShadow: [BoxShadow(color: widget.item.glow.withOpacity(0.6), blurRadius: 24)],
                    ),
                    child: Center(child: Text(widget.item.emoji, style: const TextStyle(fontSize: 54))),
                  ),
                  if (widget.item.label.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: widget.item.glow),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        if (StickerSoundEngine.soundEnabled) ...[
Icon(Icons.volume_up_rounded, color: widget.item.glow, size: 12),
const SizedBox(width: 4),
],
Text(widget.item.label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
]),
),
]),
),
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
late final AnimationController _shimmerCtrl;
int _pressedIdx = -1;
@override
void initState() {
super.initState();
// Плавный физический выкат колеса с вращением
_rollCtrl = AnimationController(
vsync: this,
duration: const Duration(milliseconds: 520),
)..forward();
// Постоянный живой неоновый блик по стеклянному ободу колеса
_shimmerCtrl = AnimationController(
vsync: this,
duration: const Duration(seconds: 4),
)..repeat();
QuickStickersStore.load().then((_) {
if (mounted) setState(() {});
});
}
@override
void dispose() {
_rollCtrl.dispose();
_shimmerCtrl.dispose();
super.dispose();
}
Future<void> _rollOutClose() async {
await _rollCtrl.reverse();
if (mounted) widget.onClose();
}
void _openSlotEditor(int slotIndex) {
showModalBottomSheet(
context: context,
backgroundColor: const Color(0xFF141620),
shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
builder: (ctx) => Padding(
padding: const EdgeInsets.all(16),
child: Column(mainAxisSize: MainAxisSize.min, children: [
Text('Слот #${slotIndex + 1} • Выберите быстрый стикер', style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w900)),
const SizedBox(height: 12),
SizedBox(
height: 220,
child: GridView.builder(
itemCount: allStreamStickers.length,
gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 0.9),
itemBuilder: (c, i) {
final st = allStreamStickers[i];
final sel = QuickStickersStore.quickIds[slotIndex] == st.id;
return GestureDetector(
onTap: () async {
await QuickStickersStore.setSlot(slotIndex, st.id);
StickerSoundEngine.playVoice(st.soundType);
if (mounted) setState(() {});
if (ctx.mounted) Navigator.pop(ctx);
},
child: Container(
decoration: BoxDecoration(
color: sel ? st.glow.withOpacity(0.25) : const Color(0xFF1B1E2C),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: sel ? st.glow : Colors.white12),
),
child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
Text(st.emoji, style: const TextStyle(fontSize: 26)),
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
Widget _dynamicCell(int idx, StickerDef st, double counterAngle, double shimmerPhase) {
final isPressed = _pressedIdx == idx;
// Лёгкое живое дыхание каждой стеклянной ячейки со сдвигом по фазе
final idlePulse = 1.0 + sin(shimmerPhase * 2 * pi + idx * 1.1) * 0.045;
final scale = isPressed ? 1.24 : idlePulse;
return Transform.rotate(
// Компенсируем вращение самого колеса, чтобы смайлик всегда оставался головой вверх!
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
scale: scale,
duration: const Duration(milliseconds: 150),
curve: Curves.easeOutBack,
child: Stack(clipBehavior: Clip.none, children: [
// Объёмная динамичная стеклянная ячейка-сфера с бликом
Container(
width: 48,
height: 48,
decoration: BoxDecoration(
shape: BoxShape.circle,
gradient: RadialGradient(
center: const Alignment(-0.35, -0.4),
radius: 0.95,
colors: [
Colors.white.withOpacity(isPressed ? 0.45 : 0.25),
st.glow.withOpacity(isPressed ? 0.35 : 0.14),
const Color(0xFF0A0F1C).withOpacity(0.55),
],
),
border: Border.all(
color: isPressed ? Colors.white : st.glow.withOpacity(0.85),
width: isPressed ? 2.0 : 1.4,
),
boxShadow: [
BoxShadow(
color: st.glow.withOpacity(isPressed ? 0.75 : 0.32),
blurRadius: isPressed ? 16 : 9,
spreadRadius: isPressed ? 2 : 0,
),
],
),
child: Center(
child: Text(
st.emoji,
style: const TextStyle(
fontSize: 25,
shadows: [Shadow(color: Colors.black54, blurRadius: 6, offset: Offset(0, 2))],
),
),
),
),
// Кнопка смены быстрого стикера
Positioned(
bottom: -2,
right: -2,
child: GestureDetector(
onTap: () => _openSlotEditor(idx),
child: Container(
padding: const EdgeInsets.all(2.5),
decoration: BoxDecoration(
color: const Color(0xFF0D111C).withOpacity(0.9),
shape: BoxShape.circle,
border: Border.all(color: const Color(0xFF00F0FF), width: 1.1),
),
child: const Icon(Icons.sync_rounded, color: Color(0xFF00F0FF), size: 9.5),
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
animation: Listenable.merge([rollCurve, _shimmerCtrl]),
builder: (context, _) {
final v = rollCurve.value;
// Колесо выкатывается справа и проворачивается вокруг своего правого центра на 180° (pi)
final slideX = (1.0 - v.clamp(0.0, 1.0)) * 195.0;
final wheelAngle = (1.0 - v) * pi;
final opacity = v.clamp(0.0, 1.0);
final shimmerPhase = _shimmerCtrl.value;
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
// Вращающееся стеклянное колесо (ось вращения — центр правого края)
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
painter: _DynamicGlassWheelPainter(shimmerPhase: shimmerPhase),
),
),
),
),
// 4 внешних слота на дуге (вращаются вместе с колесом, но сами ячейки держатся ровно)
Positioned(right: 26, top: 20, child: _dynamicCell(0, list[0], -wheelAngle, shimmerPhase)),
Positioned(right: 106, top: 64, child: _dynamicCell(1, list[1], -wheelAngle, shimmerPhase)),
Positioned(right: 106, top: 178, child: _dynamicCell(2, list[2], -wheelAngle, shimmerPhase)),
Positioned(right: 26, top: 222, child: _dynamicCell(3, list[3], -wheelAngle, shimmerPhase)),
// 2 внутренних слота
Positioned(right: 38, top: 86, child: _dynamicCell(4, list[4], -wheelAngle, shimmerPhase)),
Positioned(right: 38, top: 156, child: _dynamicCell(5, list[5], -wheelAngle, shimmerPhase)),
],
),
),
// Кнопка звука над язычком (не вращается, всегда под пальцем)
Positioned(
right: 0,
top: 82,
child: GestureDetector(
onTap: () => setState(() => StickerSoundEngine.soundEnabled = !StickerSoundEngine.soundEnabled),
child: Container(
width: 25,
height: 32,
decoration: BoxDecoration(
color: Colors.white.withOpacity(0.16),
borderRadius: const BorderRadius.horizontal(left: Radius.circular(10)),
border: Border.all(color: StickerSoundEngine.soundEnabled ? const Color(0xFF00E676) : Colors.white30),
),
child: Icon(
StickerSoundEngine.soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
color: StickerSoundEngine.soundEnabled ? const Color(0xFF00E676) : Colors.white54,
size: 14,
),
),
),
),
// Стеклянный язычок закатывания колеса
Positioned(
right: 0,
top: 122,
child: GestureDetector(
onTap: _rollOutClose,
child: Container(
width: 25,
height: 46,
decoration: BoxDecoration(
color: Colors.white.withOpacity(0.16),
borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.8)),
),
child: const Icon(Icons.chevron_right_rounded, color: Color(0xFF00F0FF), size: 20),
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
class _DynamicGlassWheelPainter extends CustomPainter {
final double shimmerPhase;
_DynamicGlassWheelPainter({required this.shimmerPhase});
@override
void paint(Canvas canvas, Size size) {
final center = Offset(size.width, size.height / 2);
final outerRect = Rect.fromCircle(center: center, radius: size.height / 2);
final innerRect = Rect.fromCircle(center: center, radius: size.height * 0.27);
// Прозрачная стеклянная заливка с живым переливом
final glassFill = Paint()
..shader = SweepGradient(
center: Alignment.centerRight,
startAngle: pi / 2,
endAngle: 3 * pi / 2,
transform: GradientRotation(shimmerPhase * 2 * pi),
colors: [
Colors.white.withOpacity(0.18),
const Color(0xFF00F0FF).withOpacity(0.14),
Colors.white.withOpacity(0.06),
const Color(0xFFFF2466).withOpacity(0.14),
Colors.white.withOpacity(0.18),
],
).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
// Живой бегущий неоновый луч по краю стекла
final animatedRim = Paint()
..style = PaintingStyle.stroke
..strokeWidth = 2.0
..shader = SweepGradient(
center: Alignment.centerRight,
transform: GradientRotation(shimmerPhase * 2 * pi),
colors: const [
Color(0xFF00F0FF),
Colors.white70,
Color(0xFFFF2466),
Color(0xFF00F0FF),
],
).createShader(outerRect);
final innerBorder = Paint()
..color = Colors.white.withOpacity(0.28)
..style = PaintingStyle.stroke
..strokeWidth = 1.2;
final path = Path()
..moveTo(center.dx, center.dy - size.height / 2)
..arcTo(outerRect, -pi / 2, -pi, false)
..lineTo(center.dx, center.dy + size.height / 2)
..close();
canvas.drawPath(path, glassFill);
canvas.drawPath(path, animatedRim);
canvas.drawArc(innerRect, -pi / 2, -pi, false, innerBorder);
for (final deg in [-135.0, -180.0, 135.0]) {
final rad = deg * pi / 180;
canvas.drawLine(
Offset(center.dx + cos(rad) * (size.height * 0.27), center.dy + sin(rad) * (size.height * 0.27)),
Offset(center.dx + cos(rad) * (size.height / 2), center.dy + sin(rad) * (size.height / 2)),
innerBorder,
);
}
}
@override
bool shouldRepaint(covariant _DynamicGlassWheelPainter oldDelegate) =>
oldDelegate.shimmerPhase != shimmerPhase;
}
