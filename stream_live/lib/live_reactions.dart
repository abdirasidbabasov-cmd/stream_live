import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class StickerDef {
  final String id;
  final String emoji;
  final String label;
  final List<Color> gradient;

  const StickerDef({
    required this.id,
    required this.emoji,
    this.label = '',
    this.gradient = const [Color(0xFF7F00FF), Color(0xFFE100FF)],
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
    this.size = 76,
  });
}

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
  static const List<StickerDef> _stickers = [
    StickerDef(
      id: 'king',
      emoji: '👑',
      label: 'VIP',
      gradient: [Color(0xFFFFB75E), Color(0xFFED8F03)],
    ),
    StickerDef(
      id: 'fire',
      emoji: '🔥',
      label: 'ТОП',
      gradient: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
    ),
    StickerDef(
      id: 'diamond',
      emoji: '💎',
      label: 'ЛЮКС',
      gradient: [Color(0xFF00C6FF), Color(0xFF0072FF)],
    ),
    StickerDef(
      id: 'heart_eyes',
      emoji: '😍',
      label: 'КРАШ',
      gradient: [Color(0xFFEC008C), Color(0xFFFC6767)],
    ),
    StickerDef(
      id: 'rocket',
      emoji: '🚀',
      label: 'ВЗЛЁТ',
      gradient: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
    ),
    StickerDef(
      id: 'kiss',
      emoji: '💋',
      label: 'ЧМОК',
      gradient: [Color(0xFFF953C6), Color(0xFFB91D73)],
    ),
    StickerDef(
      id: 'rose',
      emoji: '🌹',
      label: 'РОЗА',
      gradient: [Color(0xFFD31027), Color(0xFFEA384D)],
    ),
    StickerDef(
      id: 'money',
      emoji: '💸',
      label: 'КЭШ',
      gradient: [Color(0xFF11998E), Color(0xFF38EF7D)],
    ),
    StickerDef(
      id: 'boom',
      emoji: '💥',
      label: 'БУМ',
      gradient: [Color(0xFFF7971E), Color(0xFFFFD200)],
    ),
    StickerDef(
      id: 'party',
      emoji: '🥳',
      label: 'ТУСА',
      gradient: [Color(0xFF654EA3), Color(0xFFEAAFC8)],
    ),
  ];

  double _rotationAngle = pi; // Начальный фокус на левую дугу (видимую на экране)
  late final AnimationController _openCtrl;

  @override
  void initState() {
    super.initState();
    _openCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..forward();
  }

  @override
  void dispose() {
    _openCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double wheelSize = 270.0;
    const double radius = 102.0;
    final int count = _stickers.length;
    final double step = (2 * pi) / count;

    return ScaleTransition(
      scale: CurvedAnimation(parent: _openCtrl, curve: Curves.easeOutBack),
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            // Плавное вращение бокового колеса пальцем вверх и вниз
            _rotationAngle -= details.delta.dy * 0.014;
          });
        },
        child: SizedBox(
          width: wheelSize,
          height: wheelSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Матовый стеклянный полупрозрачный диск
              ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    width: wheelSize,
                    height: wheelSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.white.withOpacity(0.18),
                          Colors.black.withOpacity(0.35),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.32),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.45),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Объёмные стикер-бейджи по окружности
              ...List.generate(count, (index) {
                final double angle = _rotationAngle + index * step;
                final double dx = cos(angle) * radius;
                final double dy = sin(angle) * radius;
                final st = _stickers[index];

                // Увеличение стикера, который находится ровно слева по центру дуги
                final double focus = ((1.0 - cos(angle)) / 2.0).clamp(0.0, 1.0);
                final double scale = 0.72 + focus * 0.45;

                return Transform.translate(
                  offset: Offset(dx, dy),
                  child: Transform.scale(
                    scale: scale,
                    child: GestureDetector(
                      onTap: () => widget.onTrigger(st, null),
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              st.gradient.first.withOpacity(0.85),
                              st.gradient.last.withOpacity(0.85),
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.75),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: st.gradient.first.withOpacity(0.5),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              st.emoji,
                              style: const TextStyle(fontSize: 22, height: 1.05),
                            ),
                            Text(
                              st.label,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),

              // Кнопка закрытия ближе к видимому краю
              Positioned(
                left: 88,
                child: GestureDetector(
                  onTap: widget.onClose,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withOpacity(0.55),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.4),
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 26,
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

class LiveReactionsLayer extends StatelessWidget {
  final List<FloatingEmojiItem> items;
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
final y = 90 + t * 360;
final opacity = (1.0 - t).clamp(0.0, 1.0);
final scale = 0.8 + sin(t * pi) * 0.45;
Widget content;
if (widget.item.customFilePath != null &&
widget.item.customFilePath!.isNotEmpty) {
content = Image.file(
File(widget.item.customFilePath!),
width: widget.item.size * 0.85,
height: widget.item.size * 0.85,
fit: BoxFit.contain,
);
} else {
// Крупный красивый стикер-бейдж при вылете на экран
content = Container(
padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
decoration: BoxDecoration(
borderRadius: BorderRadius.circular(24),
gradient: LinearGradient(
colors: widget.item.sticker.gradient,
),
border: Border.all(color: Colors.white, width: 1.5),
boxShadow: [
BoxShadow(
color: widget.item.sticker.gradient.first.withOpacity(0.6),
blurRadius: 12,
),
],
),
child: Row(
mainAxisSize: MainAxisSize.min,
children: [
Text(
widget.item.sticker.emoji,
style: const TextStyle(fontSize: 30),
),
if (widget.item.sticker.label.isNotEmpty) ...[
const SizedBox(width: 6),
Text(
widget.item.sticker.label,
style: const TextStyle(
color: Colors.white,
fontWeight: FontWeight.w900,
fontSize: 13,
),
),
],
],
),
);
}
return Positioned(
left: x.clamp(12.0, width - 120.0),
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
