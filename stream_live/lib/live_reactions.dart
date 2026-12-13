import 'dart:math';
import 'package:flutter/material.dart';

class FloatingEmojiItem {
  final int id;
  final String emoji;
  final double startX;
  final double drift;
  final double size;

  FloatingEmojiItem({
    required this.id,
    required this.emoji,
    required this.startX,
    required this.drift,
    required this.size,
  });
}

class LiveReactionsLayer extends StatelessWidget {
  final List<FloatingEmojiItem> items;
  final Function(int id) onComplete;

  const LiveReactionsLayer({
    super.key,
    required this.items,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: items.map((item) {
          return _SingleFloatingEmoji(
            key: ValueKey(item.id),
            item: item,
            onDone: () => onComplete(item.id),
          );
        }).toList(),
      ),
    );
  }
}

class _SingleFloatingEmoji extends StatefulWidget {
  final FloatingEmojiItem item;
  final VoidCallback onDone;

  const _SingleFloatingEmoji({
    super.key,
    required this.item,
    required this.onDone,
  });

  @override
  State<_SingleFloatingEmoji> createState() => _SingleFloatingEmojiState();
}

class _SingleFloatingEmojiState extends State<_SingleFloatingEmoji>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..forward().whenComplete(() {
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
    final screenW = MediaQuery.of(context).size.width;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final t = _ctrl.value;
        final bottom = 75 + t * 340;
        final sway = sin(t * pi * 2.5) * widget.item.drift;
        final right = (screenW * widget.item.startX) + sway;
        final opacity = t < 0.15
            ? (t / 0.15)
            : (t > 0.75 ? (1.0 - (t - 0.75) / 0.25) : 1.0);
        final scale = 0.75 + sin(t * pi) * 0.45;

        return Positioned(
          bottom: bottom,
          right: right.clamp(12.0, screenW - 56.0),
          child: Opacity(
            opacity: opacity.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: scale,
              child: Text(
                widget.item.emoji,
                style: TextStyle(
                  fontSize: widget.item.size,
                  shadows: const [
                    Shadow(color: Colors.black54, blurRadius: 8),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class LiveEmojiBar extends StatelessWidget {
  final Function(String emoji) onSelect;
  const LiveEmojiBar({super.key, required this.onSelect});

  static const List<String> emojis = [
    '❤️',
    '🔥',
    '😂',
    '👏',
    '👑',
    '⚡',
    '😍',
    '🎉',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF141622).withOpacity(0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF00F0FF).withOpacity(0.4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: emojis.map((e) {
          return GestureDetector(
            onTap: () => onSelect(e),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(e, style: const TextStyle(fontSize: 22)),
            ),
          );
        }).toList(),
      ),
    );
  }
}
