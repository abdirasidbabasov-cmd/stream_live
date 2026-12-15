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
  final String name;
  final Color glow;
  final String soundType;

  const StickerDef({
    required this.id,
    required this.name,
    required this.glow,
    required this.soundType,
  });
}

const List<StickerDef> allStreamStickers = [
  StickerDef(id: 'queen_win', name: 'Победа!', glow: Color(0xFFFFD54F), soundType: 'fanfare'),
  StickerDef(id: 'cyber_cool', name: 'На стиле', glow: Color(0xFF00F0FF), soundType: 'zap'),
  StickerDef(id: 'lady_lux', name: 'Шикарно', glow: Color(0xFFE040FB), soundType: 'chime'),
  StickerDef(id: 'shock_boy', name: 'Ой-ой!', glow: Color(0xFF40C4FF), soundType: 'laugh'),
  StickerDef(id: 'facepalm', name: 'Ну да...', glow: Color(0xFFFF5277), soundType: 'clap'),
  StickerDef(id: 'neon_love', name: 'Супер!', glow: Color(0xFFFF2466), soundType: 'chime'),
  StickerDef(id: 'dj_pro', name: 'Звук Топ', glow: Color(0xFF00E676), soundType: 'zap'),
  StickerDef(id: 'wave_hi', name: 'Привет!', glow: Color(0xFF00F0FF), soundType: 'fanfare'),
];

class StickerSoundEngine {
  static bool soundEnabled = true;
  static VideoPlayerController? _fxPlayer;

  static Future<void> playVoice(String type) async {
    HapticFeedback.mediumImpact();
    if (!soundEnabled) return;
    try {
      final file = File('${Directory.systemTemp.path}/sl_chibi_$type.wav');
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

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('sl_chibi_stickers_v1');
    if (saved != null && saved.length == 6) quickIds = saved;
  }

  static Future<void> setSlot(int idx, String stickerId) async {
    if (idx < 0 || idx >= 6) return;
    quickIds[idx] = stickerId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('sl_chibi_stickers_v1', quickIds);
  }

  static List<StickerDef> getQuickStickers() {
    return List.generate(
      6,
      (i) => allStreamStickers.firstWhere((s) => s.id == quickIds[i], orElse: () => allStreamStickers.first),
    );
  }
}

/// Живой анимированный авторский чиби-персонаж Stream Live
class AnimatedChibiSticker extends StatefulWidget {
  final StickerDef sticker;
  final double size;
  final bool activeLoop;

  const AnimatedChibiSticker({
    super.key,
    required this.sticker,
    this.size = 44,
    this.activeLoop = true,
  });

  @override
  State<AnimatedChibiSticker> createState() => _AnimatedChibiStickerState();
}

class _AnimatedChibiStickerState extends State<AnimatedChibiSticker> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
    if (widget.activeLoop) {
      _ctrl.repeat(reverse: true);
    } else {
      _ctrl.forward();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _ChibiCharacterPainter(
            id: widget.sticker.id,
            glow: widget.sticker.glow,
            anim: _ctrl.value,
          ),
        );
      },
    );
  }
}

class _ChibiCharacterPainter extends CustomPainter {
  final String id;
  final Color glow;
  final double anim;

  _ChibiCharacterPainter({required this.id, required this.glow, required this.anim});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h * 0.54;
    final bobY = sin(anim * pi) * (h * 0.03);

    // 1. Внешнее неоновое свечение персонажа
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: [glow.withOpacity(0.55), glow.withOpacity(0.12), Colors.transparent],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: w * 0.5));
    canvas.drawCircle(Offset(cx, cy), w * 0.5, auraPaint);

    // Определяем стиль персонажа по id
    final isGirl = id == 'queen_win' || id == 'lady_lux' || id == 'facepalm' || id == 'neon_love' || id == 'wave_hi';
    final isRedHair = id == 'lady_lux';
    final hasGlasses = id == 'cyber_cool' || id == 'dj_pro';
    final isShocked = id == 'shock_boy';
    final isFacepalm = id == 'facepalm';

    final hairColor = isRedHair
        ? const Color(0xFFD85A28)
        : (isGirl ? const Color(0xFFF6C65B) : const Color(0xFFF3D06B));
    final hairDark = isRedHair ? const Color(0xFF8D3212) : const Color(0xFFC48B28);
    const skinColor = Color(0xFFFFD6BA);
    const skinShadow = Color(0xFFE8AC8B);

    canvas.save();
    canvas.translate(0, bobY);

    // 2. Задняя часть волос (для девушек длинные локоны)
    final hairPaint = Paint()..color = hairColor;
    final outlinePaint = Paint()
      ..color = const Color(0xFF23182B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.2, w * 0.025);

    if (isGirl) {
      final backHair = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + h * 0.06), width: w * 0.72, height: h * 0.68),
        Radius.circular(w * 0.34),
      );
      canvas.drawRRect(backHair, hairPaint);
      canvas.drawRRect(backHair, outlinePaint);
    }

    // 3. Воротник / броня / неоновый костюм снизу
    final outfitColor = isGirl ? const Color(0xFF283593) : const Color(0xFF0D47A1);
    final outfitPath = Path()
      ..moveTo(cx - w * 0.28, h * 0.88)
      ..quadraticBezierTo(cx, h * 0.72, cx + w * 0.28, h * 0.88)
      ..lineTo(cx + w * 0.22, h * 0.96)
      ..lineTo(cx - w * 0.22, h * 0.96)
      ..close();
    canvas.drawPath(outfitPath, Paint()..color = outfitColor);
    canvas.drawPath(outfitPath, outlinePaint);

    // Неоновая окантовка воротника
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, h * 0.84), width: w * 0.36, height: h * 0.16),
      0.2,
      pi - 0.4,
      false,
      Paint()
        ..color = glow
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.5, w * 0.03),
    );

    // 4. Голова (чиби-пропорции)
    final headRect = Rect.fromCenter(center: Offset(cx, cy), width: w * 0.54, height: h * 0.52);
    canvas.drawOval(headRect, Paint()..color = skinColor);
    // Лёгкий румянец на щёчках
    final blushPaint = Paint()..color = const Color(0xFFFF6E91).withOpacity(0.45);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - w * 0.15, cy + h * 0.07), width: w * 0.1, height: h * 0.05), blushPaint);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + w * 0.15, cy + h * 0.07), width: w * 0.1, height: h * 0.05), blushPaint);
    canvas.drawOval(headRect, outlinePaint);

    // 5. Чёлка / причёска сверху
    final bangsPath = Path()
..moveTo(cx - w * 0.28, cy - h * 0.04)
..quadraticBezierTo(cx - w * 0.30, cy - h * 0.34, cx, cy - h * 0.34)
..quadraticBezierTo(cx + w * 0.30, cy - h * 0.34, cx + w * 0.28, cy - h * 0.04)
..quadraticBezierTo(cx + w * 0.14, cy - h * 0.16, cx + w * 0.04, cy - h * 0.08)
..quadraticBezierTo(cx - w * 0.04, cy - h * 0.18, cx - w * 0.14, cy - h * 0.08)
..close();
canvas.drawPath(bangsPath, hairPaint);
canvas.drawPath(bangsPath, outlinePaint);
// Неоновый ободок / диадема у королевы
if (isGirl) {
canvas.drawArc(
Rect.fromCenter(center: Offset(cx, cy - h * 0.08), width: w * 0.52, height: h * 0.44),
-pi * 0.85,
pi * 0.7,
false,
Paint()
..color = const Color(0xFF00F0FF)
..style = PaintingStyle.stroke
..strokeWidth = max(2.0, w * 0.045),
);
}
// 6. Глаза и мимика (анимированные!)
final eyeY = cy + h * 0.01;
final leftEyeX = cx - w * 0.12;
final rightEyeX = cx + w * 0.12;
if (hasGlasses) {
// Крутые тёмные очки с бегущим неоновым бликом (как у парня на референсе)
final glassPaint = Paint()..color = const Color(0xFF10141F);
final rimPaint = Paint()
..color = glow
..style = PaintingStyle.stroke
..strokeWidth = max(1.4, w * 0.03);
final lLens = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(leftEyeX, eyeY), width: w * 0.20, height: h * 0.13), Radius.circular(w * 0.03));
final rLens = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(rightEyeX, eyeY), width: w * 0.20, height: h * 0.13), Radius.circular(w * 0.03));
canvas.drawRRect(lLens, glassPaint);
canvas.drawRRect(rLens, glassPaint);
canvas.drawLine(Offset(cx - w * 0.02, eyeY), Offset(cx + w * 0.02, eyeY), rimPaint);
canvas.drawRRect(lLens, rimPaint);
canvas.drawRRect(rLens, rimPaint);
// Белый блик на очках
final glintOffset = (anim - 0.5) * w * 0.05;
canvas.drawLine(
Offset(leftEyeX - w * 0.04 + glintOffset, eyeY - h * 0.03),
Offset(leftEyeX + glintOffset, eyeY + h * 0.03),
Paint()..color = Colors.white70..strokeWidth = max(1.2, w * 0.025),
);
} else if (id == 'lady_lux') {
// Изящно закрытые глаза с ресничками
final lidPaint = Paint()
..color = const Color(0xFF23182B)
..style = PaintingStyle.stroke
..strokeWidth = max(1.6, w * 0.03);
canvas.drawArc(Rect.fromCenter(center: Offset(leftEyeX, eyeY), width: w * 0.14, height: h * 0.08), 0.1, pi - 0.2, false, lidPaint);
canvas.drawArc(Rect.fromCenter(center: Offset(rightEyeX, eyeY), width: w * 0.14, height: h * 0.08), 0.1, pi - 0.2, false, lidPaint);
} else {
// Яркие аниме-глаза с живым бликом
final eyeR = isShocked ? w * 0.072 : w * 0.062;
canvas.drawCircle(Offset(leftEyeX, eyeY), eyeR, Paint()..color = Colors.white);
canvas.drawCircle(Offset(rightEyeX, eyeY), eyeR, Paint()..color = Colors.white);
final irisColor = isGirl ? const Color(0xFF00B0FF) : const Color(0xFF00E5FF);
final pupilShift = sin(anim * pi * 2) * (w * 0.012);
canvas.drawCircle(Offset(leftEyeX + pupilShift, eyeY), eyeR * 0.68, Paint()..color = irisColor);
canvas.drawCircle(Offset(rightEyeX + pupilShift, eyeY), eyeR * 0.68, Paint()..color = irisColor);
// Белые блики в глазах
canvas.drawCircle(Offset(leftEyeX - eyeR * 0.25, eyeY - eyeR * 0.25), eyeR * 0.26, Paint()..color = Colors.white);
canvas.drawCircle(Offset(rightEyeX - eyeR * 0.25, eyeY - eyeR * 0.25), eyeR * 0.26, Paint()..color = Colors.white);
if (isFacepalm) {
// Прищуренные веки сверху
canvas.drawRect(Rect.fromLTWH(leftEyeX - eyeR, eyeY - eyeR, eyeR * 2, eyeR * 0.95), Paint()..color = skinShadow);
canvas.drawRect(Rect.fromLTWH(rightEyeX - eyeR, eyeY - eyeR, eyeR * 2, eyeR * 0.95), Paint()..color = skinShadow);
}
}
// 7. Рот / эмоция
final mouthY = cy + h * 0.14;
if (id == 'queen_win' || id == 'neon_love' || id == 'wave_hi') {
// Широкая радостная улыбка
final smilePath = Path()
..moveTo(cx - w * 0.09, mouthY)
..quadraticBezierTo(cx, mouthY + h * 0.11, cx + w * 0.09, mouthY)
..close();
canvas.drawPath(smilePath, Paint()..color = const Color(0xFFFF5277));
canvas.drawPath(smilePath, outlinePaint);
} else if (isShocked) {
// Удивлённый/испуганный рот
canvas.drawOval(Rect.fromCenter(center: Offset(cx, mouthY + h * 0.02), width: w * 0.14, height: h * 0.08), Paint()..color = const Color(0xFFAD1457));
} else {
// Уверенная ухмылка
canvas.drawArc(
Rect.fromCenter(center: Offset(cx, mouthY), width: w * 0.14, height: h * 0.07),
0.15,
pi - 0.3,
false,
outlinePaint,
);
}
// 8. Анимированные руки / жесты персонажа!
final handWave = sin(anim * pi * 2) * (h * 0.05);
final handPaint = Paint()..color = Colors.white;
final cuffPaint = Paint()..color = const Color(0xFFFFCA28);
if (id == 'queen_win') {
// Обе руки подняты вверх в победном жесте (как на 3-м фото)
for (final side in [-1.0, 1.0]) {
final hx = cx + side * w * 0.33;
final hy = cy - h * 0.05 + handWave;
canvas.drawCircle(Offset(hx, hy), w * 0.075, handPaint);
canvas.drawCircle(Offset(hx, hy), w * 0.075, outlinePaint);
canvas.drawRect(Rect.fromCenter(center: Offset(hx, hy + h * 0.07), width: w * 0.12, height: h * 0.04), cuffPaint);
}
} else if (id == 'neon_love') {
// Два больших пальца вверх (как на 5-м фото)
for (final side in [-1.0, 1.0]) {
final hx = cx + side * w * 0.16;
final hy = cy + h * 0.24 - handWave.abs();
canvas.drawCircle(Offset(hx, hy), w * 0.07, handPaint);
canvas.drawCircle(Offset(hx, hy), w * 0.07, outlinePaint);
}
} else if (isFacepalm) {
// Руки у висков (как на 1-м фото)
for (final side in [-1.0, 1.0]) {
final hx = cx + side * w * 0.28;
final hy = cy + h * 0.02 + handWave * 0.4;
canvas.drawOval(Rect.fromCenter(center: Offset(hx, hy), width: w * 0.09, height: h * 0.18), handPaint);
canvas.drawOval(Rect.fromCenter(center: Offset(hx, hy), width: w * 0.09, height: h * 0.18), outlinePaint);
}
} else if (isShocked) {
// Рука на голове + летящая слеза/капля (как на 7-м фото)
final hx = cx + w * 0.20;
final hy = cy - h * 0.22 + handWave * 0.5;
canvas.drawCircle(Offset(hx, hy), w * 0.08, Paint()..color = skinColor);
canvas.drawCircle(Offset(hx, hy), w * 0.08, outlinePaint);
// Капелька слезы
canvas.drawCircle(Offset(cx - w * 0.22, cy + h * 0.08 + anim * h * 0.06), w * 0.035, Paint()..color = const Color(0xFF00E5FF));
}
// 9. Живые звёздочки / искры вокруг персонажа (как на 4, 5, 9 фото)
final starScale = 0.7 + anim * 0.5;
_drawFourPointStar(canvas, Offset(cx + w * 0.34, cy - h * 0.22), w * 0.07 * starScale, glow);
_drawFourPointStar(canvas, Offset(cx - w * 0.35, cy + h * 0.16), w * 0.055 * (1.4 - starScale), Colors.amberAccent);
canvas.restore();
}
void _drawFourPointStar(Canvas canvas, Offset c, double r, Color color) {
final p = Path()
..moveTo(c.dx, c.dy - r)
..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
..close();
canvas.drawPath(p, Paint()..color = color);
}
@override
bool shouldRepaint(covariant _ChibiCharacterPainter oldDelegate) =>
oldDelegate.anim != anim || oldDelegate.id != id;
}
class FloatingEmojiItem {
final int id;
final StickerDef sticker;
final double startX;
final double drift;
final double size;
FloatingEmojiItem({
required this.id,
required this.sticker,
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
_ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))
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
final bounce = t < 0.2 ? Curves.elasticOut.transform((t / 0.2).clamp(0.0, 1.0)) : 1.0 + sin(t * pi * 3) * 0.06;
final opacity = t < 0.1 ? (t / 0.1) : (t > 0.78 ? (1.0 - (t - 0.78) / 0.22) : 1.0);
return Positioned(
top: size.height * 0.17 - (t * 42),
left: (size.width / 2) - 64,
child: Opacity(
opacity: opacity.clamp(0.0, 1.0),
child: Transform.rotate(
angle: sin(t * pi * 4) * 0.08,
child: Transform.scale(
scale: bounce,
child: Column(mainAxisSize: MainAxisSize.min, children: [
AnimatedChibiSticker(sticker: st, size: 124, activeLoop: true),
Container(
padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 3),
decoration: BoxDecoration(
color: Colors.black87,
borderRadius: BorderRadius.circular(12),
border: Border.all(color: st.glow),
),
child: Row(mainAxisSize: MainAxisSize.min, children: [
if (StickerSoundEngine.soundEnabled) ...[
Icon(Icons.volume_up_rounded, color: st.glow, size: 12),
const SizedBox(width: 4),
],
Text(st.name, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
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
_rollCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 520))..forward();
_shimmerCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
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
Text('Слот #${slotIndex + 1} • Выберите героя Stream Live', style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w900)),
const SizedBox(height: 12),
SizedBox(
height: 220,
child: GridView.builder(
itemCount: allStreamStickers.length,
gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 0.85),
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
AnimatedChibiSticker(sticker: st, size: 46, activeLoop: true),
const SizedBox(height: 2),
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
final idlePulse = 1.0 + sin(shimmerPhase * 2 * pi + idx * 1.1) * 0.045;
final scale = isPressed ? 1.24 : idlePulse;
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
scale: scale,
duration: const Duration(milliseconds: 150),
curve: Curves.easeOutBack,
child: Stack(clipBehavior: Clip.none, children: [
Container(
width: 50,
height: 50,
decoration: BoxDecoration(
shape: BoxShape.circle,
gradient: RadialGradient(
center: const Alignment(-0.35, -0.4),
radius: 0.95,
colors: [
Colors.white.withOpacity(isPressed ? 0.45 : 0.24),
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
child: AnimatedChibiSticker(sticker: st, size: 42, activeLoop: true),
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
Positioned(right: 26, top: 20, child: _dynamicCell(0, list[0], -wheelAngle, shimmerPhase)),
Positioned(right: 106, top: 64, child: _dynamicCell(1, list[1], -wheelAngle, shimmerPhase)),
Positioned(right: 106, top: 178, child: _dynamicCell(2, list[2], -wheelAngle, shimmerPhase)),
Positioned(right: 26, top: 222, child: _dynamicCell(3, list[3], -wheelAngle, shimmerPhase)),
Positioned(right: 38, top: 86, child: _dynamicCell(4, list[4], -wheelAngle, shimmerPhase)),
Positioned(right: 38, top: 156, child: _dynamicCell(5, list[5], -wheelAngle, shimmerPhase)),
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
