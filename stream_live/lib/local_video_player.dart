import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'video_filters.dart';

class LocalVideoPlayer extends StatefulWidget {
  final String path;
  final bool autoPlay;
  const LocalVideoPlayer({super.key, required this.path, this.autoPlay = true});

  @override
  State<LocalVideoPlayer> createState() => _LocalVideoPlayerState();
}

class _LocalVideoPlayerState extends State<LocalVideoPlayer> {
  late VideoPlayerController _ctrl;
  bool _ready = false;
  bool _muted = false;
  int _filterIdx = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = VideoPlayerController.file(File(widget.path))
      ..setLooping(true)
      ..initialize().then((_) {
        if (mounted) {
          setState(() => _ready = true);
          if (widget.autoPlay) _ctrl.play();
        }
      });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF00F0FF)));
    }
    return GestureDetector(
      onTap: () {
        setState(() {
          if (_ctrl.value.isPlaying) {
            _ctrl.pause();
          } else {
            _ctrl.play();
          }
        });
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          applyStreamFilter(
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: _ctrl.value.size.width,
                height: _ctrl.value.size.height,
                child: VideoPlayer(_ctrl),
              ),
            ),
            _filterIdx,
          ),
          if (!_ctrl.value.isPlaying)
            Center(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 42),
              ),
            ),
          Positioned(
            top: 84,
            right: 14,
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _muted = !_muted;
                      _ctrl.setVolume(_muted ? 0.0 : 1.0);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
                    child: Icon(_muted ? Icons.volume_off_rounded : Icons.volume_up_rounded, color: Colors.white, size: 18),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => setState(() => _filterIdx = (_filterIdx + 1) % streamFilters.length),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: _filterIdx > 0 ? const Color(0xFFFF2466) : Colors.black54,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.auto_awesome, color: Colors.white, size: 17),
                        Text(
                          streamFilters[_filterIdx].name,
                          style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
