import 'dart:math';
import 'package:flutter/material.dart';

class FloatingEmojiItem {
  final String id;
  final String emoji;
  final double startX;

  FloatingEmojiItem({
    required this.id,
    required this.emoji,
    this.startX = 0.8,
  });
}

class RadialQuickStickerWheel extends StatelessWidget {
  final Function(String) onTrigger;
  final VoidCallback onClose;

  const RadialQuickStickerWheel({
    super.key,
    required this.onTrigger,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    const stickers = ['❤️', '🔥', '😂', '👏', '🎉', '😍'];
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.82),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...stickers.map(
            (s) => GestureDetector(
              onTap: () => onTrigger(s),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(s, style: const TextStyle(fontSize: 24)),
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
  final Function(String) onComplete;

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
            .map((item) => _FloatingEmojiItemItem(
                  key: ValueKey(item.id),
                  item: item,
                  onComplete: onComplete,
                ))
            .toList(),
      ),
    );
  }
}

class _FloatingEmojiItemItem extends StatefulWidget {
  final FloatingEmojiItem item;
  final Function(String) onComplete;

  const _FloatingEmojiItemItem({
    super.key,
    required this.item,
    required this.onComplete,
  });

  @override
  State<_FloatingEmojiItemItem> createState() => _FloatingEmojiItemItemState();
}

class _FloatingEmojiItemItemState extends State<_FloatingEmojiItemItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final double _drift;

  @override
  void initState() {
    super.initState();
    _drift = (Random().nextDouble() - 0.5) * 60;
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
        return Positioned(
          left: width * widget.item.startX + sin(t * pi * 2) * 18 + _drift * t,
          bottom: 80 + t * 320,
          child: Opacity(
            opacity: (1.0 - t).clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 0.8 + sin(t * pi) * 0.4,
              child: Text(widget.item.emoji, style: const TextStyle(fontSize: 32)),
            ),
          ),
        );
      },
    );
  }
}
