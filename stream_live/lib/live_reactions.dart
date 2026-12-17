import 'dart:io';
import 'dart:math';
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

class RadialQuickStickerWheel extends StatelessWidget {
  final void Function(StickerDef st, String? customPath) onTrigger;
  final VoidCallback onClose;

  const RadialQuickStickerWheel({
    super.key,
    required this.onTrigger,
    required this.onClose,
  });

  static const List<StickerDef> _defaultStickers = [
    StickerDef(id: 'heart', emoji: '❤️', label: 'Heart'),
    StickerDef(id: 'fire', emoji: '🔥', label: 'Fire'),
    StickerDef(id: 'laugh', emoji: '😂', label: 'Laugh'),
    StickerDef(id: 'clap', emoji: '👏', label: 'Clap'),
    StickerDef(id: 'party', emoji: '🎉', label: 'Party'),
    StickerDef(id: 'love', emoji: '😍', label: 'Love'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.84),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ..._defaultStickers.map(
            (st) => GestureDetector(
              onTap: () => onTrigger(st, null),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(st.emoji, style: const TextStyle(fontSize: 24)),
              ),
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onClose,
            child: const Icon(Icons.close, color: Colors.white70, size: 20),
          ),
        ],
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
