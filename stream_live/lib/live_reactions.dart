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

/// Боковое вращающееся стеклянное колесо с 14 стикерами-картинками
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

  double _rotationAngle = pi;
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
    const double wheelSize = 310.0;
    const double radius = 122.0;
    final int count = _stickers.length;
    final double step = (2 * pi) / count;

    return ScaleTransition(
      scale: CurvedAnimation(parent: _openCtrl, curve: Curves.easeOutBack),
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _rotationAngle -= details.delta.dy * 0.013;
          });
        },
        child: SizedBox(
          width: wheelSize,
          height: wheelSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Полупрозрачный матовый стеклянный диск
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
                          Colors.white.withOpacity(0.16),
                          Colors.black.withOpacity(0.40),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.32),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.45),
                          blurRadius: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // 14 стикеров-картинок по окружности
              ...List.generate(count, (index) {
                final double angle = _rotationAngle + index * step;
                final double dx = cos(angle) * radius;
                final double dy = sin(angle) * radius;
                final st = _stickers[index];

                final double focus = ((1.0 - cos(angle)) / 2.0).clamp(0.0, 1.0);
                final double scale = 0.72 + focus * 0.48;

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
                          color: Colors.black.withOpacity(0.35),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3 + focus * 0.5),
                            width: 1.5,
                          ),
                          boxShadow: [
                            if (focus > 0.7)
                              BoxShadow(
                                color: Colors.cyanAccent.withOpacity(0.4),
                                blurRadius: 10,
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
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),

              // Кнопка сворачивания колеса с левого видимого края
              Positioned(
                left: 96,
                child: GestureDetector(
                  onTap: widget.onClose,
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withOpacity(0.6),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.4),
                        width: 1.2,
                      ),
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                      size: 24,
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
