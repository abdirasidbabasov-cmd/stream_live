import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StickerDef {
  final String id;
  final String emoji;
  final String name;
  final Color glow;
  const StickerDef({required this.id, required this.emoji, required this.name, required this.glow});
}

const List<StickerDef> allStreamStickers = [
  StickerDef(id: 'dragon', emoji: '🐲', name: 'Дракон', glow: Color(0xFFFF2466)),
  StickerDef(id: 'king', emoji: '👑', name: 'Король', glow: Colors.amber),
  StickerDef(id: 'bolt', emoji: '⚡', name: 'NEON', glow: Color(0xFF00F0FF)),
  StickerDef(id: 'fire', emoji: '🔥', name: 'Огонь', glow: Color(0xFFFF6D00)),
  StickerDef(id: 'laugh', emoji: '🤣', name: 'Смех', glow: Colors.amberAccent),
  StickerDef(id: 'heart', emoji: '💖', name: 'Лайк', glow: Color(0xFFFF2466)),
  StickerDef(id: 'ninja', emoji: '🥷', name: 'Тень', glow: Color(0xFF00E5FF)),
  StickerDef(id: 'robot', emoji: '🤖', name: 'Бот', glow: Color(0xFF00E676)),
  StickerDef(id: 'alien', emoji: '👾', name: 'Геймер', glow: Color(0xFFD500F9)),
  StickerDef(id: 'rocket', emoji: '🚀', name: 'В Топ', glow: Color(0xFFFF3D00)),
  StickerDef(id: 'clap', emoji: '👏', name: 'Браво', glow: Color(0xFF00F0FF)),
  StickerDef(id: 'party', emoji: '🎉', name: 'Салют', glow: Colors.pinkAccent),
  StickerDef(id: 'cool', emoji: '😎', name: 'Стиль', glow: Color(0xFF00B0FF)),
  StickerDef(id: 'love', emoji: '😍', name: 'Любовь', glow: Color(0xFFFF1744)),
  StickerDef(id: 'bomb', emoji: '💥', name: 'Бум', glow: Colors.orangeAccent),
  StickerDef(id: 'wolf', emoji: '🐺', name: 'Волк', glow: Color(0xFF00F0FF)),
];

class QuickStickersStore {
  static List<String> quickIds = ['dragon', 'king', 'bolt', 'fire', 'laugh', 'heart'];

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
    return List.generate(6, (i) => allStreamStickers.firstWhere((s) => s.id == quickIds[i], orElse: () => allStreamStickers.first));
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
  FloatingEmojiItem({required this.id, required this.emoji, this.label = '', this.glow = const Color(0xFF00F0FF), required this.startX, required this.drift, required this.size});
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
        children: items.map((item) => _AnimatedHeroSticker(key: ValueKey(item.id), item: item, onDone: () => onComplete(item.id))).toList(),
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
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward().whenComplete(() { if (mounted) widget.onDone(); });
  }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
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
                    width: 92, height: 92,
                    decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [widget.item.glow.withOpacity(0.55), Colors.transparent]), boxShadow: [BoxShadow(color: widget.item.glow.withOpacity(0.6), blurRadius: 24)]),
                    child: Center(child: Text(widget.item.emoji, style: const TextStyle(fontSize: 54))),
                  ),
                  if (widget.item.label.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(12), border: Border.all(color: widget.item.glow)),
                      child: Text(widget.item.label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900)),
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

class _RadialQuickStickerWheelState extends State<RadialQuickStickerWheel> with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    )..forward();
    QuickStickersStore.load().then((_) { if (mounted) setState(() {}); });
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _smoothClose() async {
    await _anim.reverse();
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
                    if (mounted) setState(() {});
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Container(
                    decoration: BoxDecoration(color: sel ? st.glow.withOpacity(0.25) : const Color(0xFF1B1E2C), borderRadius: BorderRadius.circular(14), border: Border.all(color: sel ? st.glow : Colors.white12)),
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

  Widget _slotBubble(int idx, StickerDef st) {
    return GestureDetector(
      onTap: () => widget.onTrigger(st),
      onLongPress: () => _openSlotEditor(idx),
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.10),
            border: Border.all(color: st.glow.withOpacity(0.85), width: 1.4),
            boxShadow: [BoxShadow(color: st.glow.withOpacity(0.28), blurRadius: 8)],
          ),
          child: Center(child: Text(st.emoji, style: const TextStyle(fontSize: 23))),
        ),
        Positioned(
          bottom: -2, right: -2,
          child: GestureDetector(
            onTap: () => _openSlotEditor(idx),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(color: const Color(0xFF0D111C).withOpacity(0.85), shape: BoxShape.circle, border: Border.all(color: const Color(0xFF00F0FF))),
child: const Icon(Icons.sync_rounded, color: Color(0xFF00F0FF), size: 9.5),
),
),
),
]),
);
}
@override
Widget build(BuildContext context) {
final list = QuickStickersStore.getQuickStickers();
final curve = CurvedAnimation(parent: _anim, curve: Curves.easeOutBack, reverseCurve: Curves.easeInCubic);
return AnimatedBuilder(
animation: curve,
builder: (context, child) {
final v = curve.value.clamp(0.0, 1.15);
final slideX = (1.0 - v.clamp(0.0, 1.0)) * 185.0;
final rotAngle = (1.0 - v.clamp(0.0, 1.0)) * 0.45;
return Transform.translate(
offset: Offset(slideX, 0),
child: Opacity(
opacity: v.clamp(0.0, 1.0),
child: Transform.rotate(
alignment: Alignment.centerRight,
angle: rotAngle,
child: child,
),
),
);
},
child: SizedBox(
width: 190,
height: 280,
child: Stack(
clipBehavior: Clip.none,
children: [
// Стеклянный полукруглый сектор с размытием фона (Glassmorphism)
Positioned(
right: 0,
top: 0,
bottom: 0,
width: 175,
child: ClipPath(
clipper: _SemiCircleClipper(),
child: BackdropFilter(
filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
child: CustomPaint(painter: _GlassWheelPainter()),
),
),
),
// 4 внешних слота строго внутри полукруга
Positioned(right: 26, top: 18, child: _slotBubble(0, list[0])),
Positioned(right: 102, top: 62, child: _slotBubble(1, list[1])),
Positioned(right: 102, top: 172, child: _slotBubble(2, list[2])),
Positioned(right: 26, top: 216, child: _slotBubble(3, list[3])),
// 2 внутренних слота строго внутри малой дуги
Positioned(right: 36, top: 82, child: _slotBubble(4, list[4])),
Positioned(right: 36, top: 152, child: _slotBubble(5, list[5])),
// Стеклянный язычок закрытия колеса справа
Positioned(
right: 0,
top: 117,
child: GestureDetector(
onTap: _smoothClose,
child: Container(
width: 24,
height: 46,
decoration: BoxDecoration(
color: Colors.white.withOpacity(0.14),
borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.75)),
),
child: const Icon(Icons.chevron_right_rounded, color: Color(0xFF00F0FF), size: 20),
),
),
),
],
),
),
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
class _GlassWheelPainter extends CustomPainter {
@override
void paint(Canvas canvas, Size size) {
final center = Offset(size.width, size.height / 2);
final outerRect = Rect.fromCircle(center: center, radius: size.height / 2);
final innerRect = Rect.fromCircle(center: center, radius: size.height * 0.27);
// Полупрозрачная стеклянная заливка с легким неоновым бликом
final glassFill = Paint()
..shader = LinearGradient(
begin: Alignment.topLeft,
end: Alignment.bottomRight,
colors: [
Colors.white.withOpacity(0.16),
const Color(0xFF00F0FF).withOpacity(0.08),
const Color(0xFFFF2466).withOpacity(0.08),
],
).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
final borderPaint = Paint()
..color = Colors.white.withOpacity(0.32)
..style = PaintingStyle.stroke
..strokeWidth = 1.3;
final neonRimPaint = Paint()
..color = const Color(0xFF00F0FF).withOpacity(0.55)
..style = PaintingStyle.stroke
..strokeWidth = 1.6;
final path = Path()
..moveTo(center.dx, center.dy - size.height / 2)
..arcTo(outerRect, -pi / 2, -pi, false)
..lineTo(center.dx, center.dy + size.height / 2)
..close();
canvas.drawPath(path, glassFill);
canvas.drawPath(path, neonRimPaint);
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
