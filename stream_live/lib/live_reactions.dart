import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class StickerDef {
  final String id;
  final String emoji;
  final String? assetPath;

  const StickerDef({
    required this.id,
    this.emoji = '✨',
    this.assetPath,
  });
}

class FloatingEmojiItem {
  final int id;
  final StickerDef sticker;
  final String? customFilePath;
  final double startX;
  final double drift;
  final double size;

  const FloatingEmojiItem({
    required this.id,
    required this.sticker,
    this.customFilePath,
    this.startX = 0.5,
    this.drift = 16,
    this.size = 86,
  });
}

/// Компактная нижняя панель быстрых смайликов рядом с плейлистом
class QuickEmojiBar extends StatelessWidget {
  final void Function(StickerDef st, String? customPath) onTrigger;

  const QuickEmojiBar({
    super.key,
    required this.onTrigger,
  });

  static const List<StickerDef> _emojis = [
    StickerDef(id: 'e_heart', emoji: '❤️'),
    StickerDef(id: 'e_fire', emoji: '🔥'),
    StickerDef(id: 'e_laugh', emoji: '😂'),
    StickerDef(id: 'e_clap', emoji: '👏'),
    StickerDef(id: 'e_party', emoji: '🎉'),
    StickerDef(id: 'e_love', emoji: '😍'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.75),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _emojis
            .map(
              (st) => GestureDetector(
                onTap: () => onTrigger(st, null),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Text(st.emoji, style: const TextStyle(fontSize: 22)),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

/// Двухрядное секторное вращающееся полуколесо (как в игровом колесе эмоций)
class RadialQuickStickerWheel extends StatefulWidget {
  final void Function(StickerDef st, String? customPath) onTrigger;
  final VoidCallback onClose;

  const RadialQuickStickerWheel({
    super.key,
    required this.onTrigger,
    required this.onClose,
  });

  @override
  State<RadialQuickStickerWheel> createState() =>
      _RadialQuickStickerWheelState();
}

class _RadialQuickStickerWheelState extends State<RadialQuickStickerWheel>
    with SingleTickerProviderStateMixin {
  static final List<StickerDef> _stickers = List.generate(
    14,
    (i) => StickerDef(
      id: 'sticker_${i + 1}',
      assetPath: 'assets/stickers/${i + 1}.jpeg',
    ),
  );

  double _rotationAngle = 0.0;
  late final AnimationController _openCtrl;

  @override
  void initState() {
    super.initState();
    _openCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    )..forward();
  }

  @override
  void dispose() {
    _openCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Размеры полудиска (левая половина круга выступает от правого края экрана)
    const double outerRadius = 165.0;
    const double midRadius = 108.0;
    const double innerRadius = 52.0;
    const int sectorsCount = 7; // 7 секторов × 2 кольца = 14 стикеров
    const double sectorAngle = (2 * pi) / sectorsCount;

    const double innerItemR = (innerRadius + midRadius) / 2; // 80.0
    const double outerItemR = (midRadius + outerRadius) / 2; // 136.5

    return ScaleTransition(
      scale: CurvedAnimation(parent: _openCtrl, curve: Curves.easeOutBack),
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            // Плавное вращение всего секторного диска пальцем вверх-вниз
            _rotationAngle -= details.delta.dy * 0.012;
          });
        },
        child: SizedBox(
          width: outerRadius + 16,
          height: outerRadius * 2 + 16,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Стеклянный полудиск с секторной сеткой (вращается вместе со стикерами)
              Positioned(
                right: -outerRadius,
                top: 8,
                child: ClipPath(
                  clipper: _LeftHalfRingClipper(
                    outerRadius: outerRadius,
                    innerRadius: innerRadius,
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: CustomPaint(
                      size: Size(outerRadius * 2, outerRadius * 2),
                      painter: _SectorWheelPainter(
                        rotationAngle: _rotationAngle,
                        outerRadius: outerRadius,
                        midRadius: midRadius,
                        innerRadius: innerRadius,
                        sectorsCount: sectorsCount,
                      ),
                    ),
                  ),
                ),
              ),

              // 14 стикеров в 2 кольцах внутри секторов
              ...List.generate(_stickers.length, (index) {
                final bool isInner = index % 2 == 0;
                final int sectorIdx = index ~/ 2;
                final double itemRadius = isInner ? innerItemR : outerItemR;
                final double angle =
                    _rotationAngle + (sectorIdx + 0.5) * sectorAngle;

                // Центр круга находится строго на правом крае контейнера (right: 0, centerY: outerRadius + 8)
                final double dx = cos(angle) * itemRadius;
                final double dy = sin(angle) * itemRadius;

                // Показываем только стикеры, находящиеся в видимой левой полусфере (dx <= 15)
                if (dx > 20) return const SizedBox.shrink();

                final st = _stickers[index];
                final double itemSize = isInner ? 40.0 : 46.0;

                return Positioned(
                  right: -dx - itemSize / 2,
                  top: (outerRadius + 8) + dy - itemSize / 2,
                  child: GestureDetector(
                    onTap: () => widget.onTrigger(st, null),
                    child: Container(
                      width: itemSize,
                      height: itemSize,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF0E1B2A).withOpacity(0.85),
                        border: Border.all(
                          color: const Color(0xFF38BDF8).withOpacity(0.75),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0284C7).withOpacity(0.35),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          st.assetPath!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Center(
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),

              // Центральный язычок закрытия (как на скриншоте)
              Positioned(
                right: 0,
                top: (outerRadius + 8) - 24,
                child: GestureDetector(
                  onTap: widget.onClose,
                  child: Container(
                    width: 28,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10253A).withOpacity(0.92),
                      borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(14),
                      ),
                      border: Border.all(
                        color: const Color(0xFF38BDF8).withOpacity(0.6),
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Обрезка стеклянного размытия строго в форму левого полукольца
class _LeftHalfRingClipper extends CustomClipper<Path> {
  final double outerRadius;
  final double innerRadius;

  _LeftHalfRingClipper({
    required this.outerRadius,
    required this.innerRadius,
  });

  @override
  Path getClip(Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final path = Path()
      ..moveTo(center.dx, center.dy - outerRadius)
      ..arcTo(
        Rect.fromCircle(center: center, radius: outerRadius),
        -pi / 2,
        -pi,
        false,
      )
      ..lineTo(center.dx, center.dy + innerRadius)
      ..arcTo(
        Rect.fromCircle(center: center, radius: innerRadius),
        pi / 2,
        pi,
        false,
      )
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant _LeftHalfRingClipper oldClipper) => false;
}

/// Отрисовка полупрозрачного тёмно-синего стекла и светящихся перегородок секторов
class _SectorWheelPainter extends CustomPainter {
final double rotationAngle;
final double outerRadius;
final double midRadius;
final double innerRadius;
final int sectorsCount;
_SectorWheelPainter({
required this.rotationAngle,
required this.outerRadius,
required this.midRadius,
required this.innerRadius,
required this.sectorsCount,
});
@override
void paint(Canvas canvas, Size size) {
final center = Offset(size.width / 2, size.height / 2);
// Полупрозрачная тёмно-стеклянная заливка
final bgPaint = Paint()
..color = const Color(0xFF0A1624).withOpacity(0.76)
..style = PaintingStyle.fill;
canvas.drawCircle(center, outerRadius, bgPaint);
// Светящиеся бирюзовые линии секторов и колец
final linePaint = Paint()
..color = const Color(0xFF38BDF8).withOpacity(0.45)
..style = PaintingStyle.stroke
..strokeWidth = 1.6;
// Внешняя, средняя и внутренняя дуги
canvas.drawCircle(center, outerRadius - 1, linePaint);
canvas.drawCircle(center, midRadius, linePaint);
canvas.drawCircle(center, innerRadius, linePaint);
// Радиальные перегородки секторов (крутятся вместе с колесом)
final double step = (2 * pi) / sectorsCount;
for (int i = 0; i < sectorsCount; i++) {
final double a = rotationAngle + i * step;
final p1 = Offset(
center.dx + cos(a) * innerRadius,
center.dy + sin(a) * innerRadius,
);
final p2 = Offset(
center.dx + cos(a) * outerRadius,
center.dy + sin(a) * outerRadius,
);
canvas.drawLine(p1, p2, linePaint);
}
}
@override
bool shouldRepaint(covariant _SectorWheelPainter oldDelegate) {
return oldDelegate.rotationAngle != rotationAngle;
}
}
class LiveReactionsLayer extends StatelessWidget {
final List items;
final void Function(int id) onComplete;
const LiveReactionsLayer({
super.key,
required this.items,
required this.onComplete,
});
@override
Widget build(BuildContext context) {
return IgnorePointer(
child: Stack(
children: items
.map(
(item) => _FloatingEmojiWidget(
key: ValueKey(item.id),
item: item,
onComplete: onComplete,
),
)
.toList(),
),
);
}
}
class _FloatingEmojiWidget extends StatefulWidget {
final FloatingEmojiItem item;
final void Function(int id) onComplete;
const _FloatingEmojiWidget({
super.key,
required this.item,
required this.onComplete,
});
@override
State<_FloatingEmojiWidget> createState() => _FloatingEmojiWidgetState();
}
class _FloatingEmojiWidgetState extends State<_FloatingEmojiWidget>
with SingleTickerProviderStateMixin {
late final AnimationController _ctrl;
late final double _direction;
@override
void initState() {
super.initState();
_direction = Random().nextBool() ? 1.0 : -1.0;
_ctrl = AnimationController(
vsync: this,
duration: const Duration(milliseconds: 2400),
)..forward().whenComplete(() {
if (mounted) widget.onComplete(widget.item.id);
});
}
@override
void dispose() {
_ctrl.dispose();
super.dispose();
}
@override
Widget build(BuildContext context) {
final width = MediaQuery.of(context).size.width;
return AnimatedBuilder(
animation: _ctrl,
builder: (context, child) {
final t = _ctrl.value;
final x = width * widget.item.startX +
sin(t * pi * 2) * widget.item.drift * _direction;
final y = 95 + t * 360;
final opacity = (1.0 - t).clamp(0.0, 1.0);
final scale = 0.85 + sin(t * pi) * 0.4;
Widget content;
if (widget.item.customFilePath != null &&
widget.item.customFilePath!.isNotEmpty) {
content = ClipRRect(
borderRadius: BorderRadius.circular(20),
child: Image.file(
File(widget.item.customFilePath!),
width: widget.item.size,
height: widget.item.size,
fit: BoxFit.cover,
),
);
} else if (widget.item.sticker.assetPath != null) {
content = Container(
width: widget.item.size,
height: widget.item.size,
decoration: BoxDecoration(
shape: BoxShape.circle,
border: Border.all(color: Colors.white.withOpacity(0.85), width: 2),
boxShadow: [
BoxShadow(
color: Colors.black.withOpacity(0.4),
blurRadius: 12,
),
],
),
child: ClipOval(
child: Image.asset(
widget.item.sticker.assetPath!,
fit: BoxFit.cover,
),
),
);
} else {
content = Text(
widget.item.sticker.emoji,
style: const TextStyle(fontSize: 34),
);
}
return Positioned(
left: x.clamp(12.0, width - widget.item.size - 12.0),
bottom: y,
child: Opacity(
opacity: opacity,
child: Transform.scale(
scale: scale,
child: content,
),
),
);
},
);
}
}
