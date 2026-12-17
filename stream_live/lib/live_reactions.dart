import 'dart:io';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';

class StickerDef {
  final String id;
  final String emoji;
  final String label;

  const StickerDef({
    required this.id,
    required this.emoji,
    this.label = '',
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
    this.size = 64,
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
    StickerDef(id: 'heart', emoji: '❤️', label: 'Heart'),
    StickerDef(id: 'fire', emoji: '🔥', label: 'Fire'),
    StickerDef(id: 'laugh', emoji: '😂', label: 'Laugh'),
    StickerDef(id: 'clap', emoji: '👏', label: 'Clap'),
    StickerDef(id: 'party', emoji: '🎉', label: 'Party'),
    StickerDef(id: 'love', emoji: '😍', label: 'Love'),
    StickerDef(id: 'crown', emoji: '👑', label: 'Crown'),
    StickerDef(id: 'rocket', emoji: '🚀', label: 'Rocket'),
    StickerDef(id: 'diamond', emoji: '💎', label: 'Diamond'),
    StickerDef(id: 'star', emoji: '🤩', label: 'Star'),
  ];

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
    const double wheelSize = 230.0;
    const double radius = 84.0;
    final int count = _stickers.length;
    final double step = (2 * pi) / count;

    return ScaleTransition(
      scale: CurvedAnimation(parent: _openCtrl, curve: Curves.easeOutBack),
      alignment: Alignment.bottomRight,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _rotationAngle -= details.delta.dy * 0.015;
          });
        },
        child: Container(
          width: wheelSize,
          height: wheelSize,
          margin: const EdgeInsets.only(right: 4, bottom: 4),
          child: Stack(
            alignment: Alignment.center,
            children: [
              ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    width: wheelSize,
                    height: wheelSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.18),
                          Colors.white.withOpacity(0.05),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.28),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.35),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ...List.generate(count, (index) {
                final double angle = _rotationAngle + index * step;
                final double dx = cos(angle) * radius;
                final double dy = sin(angle) * radius;
                final st = _stickers[index];
                final double focus = ((1.0 - cos(angle)) / 2.0).clamp(0.0, 1.0);
                final double scale = 0.8 + focus * 0.35;

                return Transform.translate(
                  offset: Offset(dx, dy),
                  child: Transform.scale(
                    scale: scale,
                    child: GestureDetector(
                      onTap: () => widget.onTrigger(st, null),
                      child: Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.10 + focus * 0.12),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                          ),
                        ),
                        child: Text(
                          st.emoji,
                          style: const TextStyle(fontSize: 24),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              GestureDetector(
                onTap: widget.onClose,
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.45),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.35),
                      width: 1.2,
                    ),
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 22,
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
      duration: const Duration(milliseconds: 2200),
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
        final y = 80 + t * 340;
        final opacity = (1.0 - t).clamp(0.0, 1.0);
        final scale = 0.75 + sin(t * pi) * 0.35;

        Widget content;
        if (widget.item.customFilePath != null &&
            widget.item.customFilePath!.isNotEmpty) {
          content = Image.file(
            File(widget.item.customFilePath!),
            width: widget.item.size * 0.55,
            height: widget.item.size * 0.55,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => Text(
              widget.item.sticker.emoji,
              style: TextStyle(fontSize: widget.item.size * 0.4),
            ),
          );
        } else {
          content = Text(
            widget.item.sticker.emoji,
            style: TextStyle(fontSize: widget.item.size * 0.4),
          );
        }

        return Positioned(
          left: x,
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
